/**
 * Memory maintenance extension
 *
 * - session_start: deterministic prune only (sessions >10d with 0 resume
 *   usage; daily files >10d from already-frozen weeks only). No LLM here.
 * - tool_result: record recall hits for memory_search / memory_read into
 *   usage-ledger.json (only files actually interacted with get an entry).
 * - /memory-maintain: prune + weekly freeze (7d, current model) +
 *   monthly compaction (4 weeklies) + vital proposal.
 *   dry-run previews only. approve <YYYY-MM> distills a vital proposal.
 *
 * Nothing is rm'd directly: everything goes to
 * ~/.pi/agent/memory-trash/<YYYY-MM-DD>/ with a manifest, purged after
 * 10 days. Weekly/monthly freeze output is verified before raw inputs
 * are moved. Monthly vitals are never auto-written to MEMORY.md.
 */

import { execSync } from "node:child_process";
import {
	existsSync,
	mkdirSync,
	readdirSync,
	readFileSync,
	renameSync,
	rmSync,
	statSync,
	writeFileSync,
} from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";
import type { ExtensionAPI, ExtensionContext } from "@earendil-works/pi-coding-agent";

const DAILY_RETENTION_DAYS = 10;
const FREEZE_MIN_AGE_DAYS = 7;
const SESSION_RETENTION_DAYS = 10;
const TRASH_RETENTION_DAYS = 10;
const MONTHLY_MIN_SEVERITY = 50;
const VITAL_MIN_SEVERITY = 80;
const LOCAL_PROVIDER = "llamacpp";
const LOCAL_MODEL = "NIXA";

type LedgerEntry = { hits: number; lastUsed: string; firstUsed: string };
type Ledger = { entries: Record<string, LedgerEntry> };

const HOME = homedir();
const MEMORY_DIR =
	process.env.PI_MEMORY_DIR?.trim() || join(HOME, ".pi/agent/memory");
const SESSIONS_DIR = join(HOME, ".pi/agent/sessions");
const TRASH_DIR = join(HOME, ".pi/agent/memory-trash");
const PROPOSALS_DIR = join(HOME, ".pi/agent/memory-maintain/proposals");
const LEDGER_PATH = join(MEMORY_DIR, "usage-ledger.json");

function todayStr(d = new Date()): string {
	const y = d.getFullYear();
	const m = String(d.getMonth() + 1).padStart(2, "0");
	const day = String(d.getDate()).padStart(2, "0");
	return `${y}-${m}-${day}`;
}

function dateOnly(s: string): Date {
	return new Date(`${s}T00:00:00`);
}

function ageDays(fileDate: string, today = new Date()): number {
	return Math.floor((dateOnly(todayStr(today)).getTime() - dateOnly(fileDate).getTime()) / 86400000);
}

function ageDaysFromMtime(mtimeMs: number, today = new Date()): number {
	// Normalize mtime to its local date first, so a file modified at 23:59
	// yesterday is not one day younger than a file from yesterday 00:01.
	return Math.floor((dateOnly(todayStr(today)).getTime() - dateOnly(todayStr(new Date(mtimeMs))).getTime()) / 86400000);
}

/** ISO-8601 week key, e.g. 2026-W51, and the Monday/Sunday of that week. */
function isoWeekInfo(fileDate: string): { key: string; monday: string; sunday: string } {
	const d = dateOnly(fileDate);
	const day = d.getDay() || 7; // Mon=1 .. Sun=7
	const monday = new Date(d);
	monday.setDate(d.getDate() - day + 1);
	const sunday = new Date(monday);
	sunday.setDate(monday.getDate() + 6);
	// ISO week number: Thursday of the week determines the year.
	const thursday = new Date(monday);
	thursday.setDate(monday.getDate() + 3);
	const isoYear = thursday.getFullYear();
	const yearStart = new Date(isoYear, 0, 1);
	const firstThursday = new Date(yearStart);
	firstThursday.setDate(yearStart.getDate() + ((4 - (yearStart.getDay() || 7) + 7) % 7));
	const week = 1 + Math.round((thursday.getTime() - firstThursday.getTime()) / (7 * 86400000));
	return {
		key: `${isoYear}-W${String(week).padStart(2, "0")}`,
		monday: todayStr(monday),
		sunday: todayStr(sunday),
	};
}

function loadLedger(): Ledger {
	try {
		const parsed = JSON.parse(readFileSync(LEDGER_PATH, "utf8")) as Ledger;
		if (parsed && typeof parsed.entries === "object" && parsed.entries !== null && !Array.isArray(parsed.entries)) return parsed;
	} catch {
		/* fall through to empty ledger */
	}
	return { entries: {} };
}

function saveLedger(ledger: Ledger): void {
	mkdirSync(MEMORY_DIR, { recursive: true });
	// Write-then-rename so a killed write never leaves a corrupt ledger
	// (a corrupt ledger loads as empty, losing all usage history).
	const tmp = `${LEDGER_PATH}.tmp`;
	writeFileSync(tmp, JSON.stringify(ledger, null, 2) + "\n");
	renameSync(tmp, LEDGER_PATH);
}

function recordUsage(key: string): void {
	const ledger = loadLedger();
	const now = new Date().toISOString();
	const entry = ledger.entries[key];
	if (entry) {
		entry.hits += 1;
		entry.lastUsed = now;
	} else {
		ledger.entries[key] = { hits: 1, lastUsed: now, firstUsed: now };
	}
	saveLedger(ledger);
}

function hitsFor(ledger: Ledger, key: string): number {
	return ledger.entries[key]?.hits ?? 0;
}

function listDailyFiles(): string[] {
	const dir = join(MEMORY_DIR, "daily");
	if (!existsSync(dir)) return [];
	return readdirSync(dir)
		.filter((f) => /^\d{4}-\d{2}-\d{2}\.md$/.test(f))
		.sort();
}

function listSessionFiles(): { path: string; mtimeMs: number }[] {
	const out: { path: string; mtimeMs: number }[] = [];
	const walk = (dir: string) => {
		for (const name of readdirSync(dir, { withFileTypes: true })) {
			const p = join(dir, name.name);
			if (name.isDirectory()) walk(p);
			else if (name.name.endsWith(".jsonl")) out.push({ path: p, mtimeMs: statSync(p).mtimeMs });
		}
	};
	if (existsSync(SESSIONS_DIR)) walk(SESSIONS_DIR);
	return out.sort((a, b) => a.mtimeMs - b.mtimeMs);
}

function listFiles(dir: string, pattern: RegExp): string[] {
	if (!existsSync(dir)) return [];
	return readdirSync(dir).filter((f) => pattern.test(f)).sort();
}

function currentSessionPath(ctx: ExtensionContext): string | null {
	try {
		const id = (ctx.sessionManager as { getSessionId?: () => string }).getSessionId?.();
		if (!id) return null;
		return listSessionFiles().find((f) => f.path.endsWith(`_${id}.jsonl`))?.path ?? null;
	} catch {
		return null;
	}
}

type ManifestEntry = { path: string; destination: string; reason: string; mtime: string; hits: number };

function moveToTrash(absPath: string, relPath: string, reason: string, hits: number): string {
	const dayDir = join(TRASH_DIR, todayStr());
	const dest = join(dayDir, relPath);
	mkdirSync(join(dest, ".."), { recursive: true });
	const manifestPath = join(dayDir, "manifest.json");
	let manifest: ManifestEntry[] = [];
	if (existsSync(manifestPath)) {
		try {
			manifest = JSON.parse(readFileSync(manifestPath, "utf8")) as ManifestEntry[];
		} catch {
			// Preserve the corrupt manifest instead of discarding its history.
			const backup = manifestPath.replace(/\.json$/, `.corrupt-${Date.now()}.json`);
			renameSync(manifestPath, backup);
			manifest = [];
		}
	}
	manifest.push({ path: relPath, destination: dest, reason, mtime: new Date(statSync(absPath).mtimeMs).toISOString(), hits });
	writeFileSync(manifestPath, JSON.stringify(manifest, null, 2) + "\n");
	renameSync(absPath, dest);
	return dest;
}

function purgeTrash(dryRun: boolean): string[] {
	const purged: string[] = [];
	if (!existsSync(TRASH_DIR)) return purged;
	for (const name of readdirSync(TRASH_DIR)) {
		if (!/^\d{4}-\d{2}-\d{2}$/.test(name)) continue;
		if (ageDays(name) > TRASH_RETENTION_DAYS) {
			if (dryRun) purged.push(`${name} (would purge)`);
			else {
				rmSync(join(TRASH_DIR, name), { recursive: true, force: true });
				purged.push(name);
			}
		}
	}
	return purged;
}

function prune(ctx: ExtensionContext, dryRun: boolean): string[] {
	const ledger = loadLedger();
	const report: string[] = [];
	const current = currentSessionPath(ctx);

	// Daily files: >10d old, only when their week is already frozen.
	// Unfrozen weeks stay until a /memory-maintain run freezes them first
	// (freeze, then prune), so a freeze never sees a stubbed file set.
	for (const name of listDailyFiles()) {
		const date = name.slice(0, 10);
		if (ageDays(date) > DAILY_RETENTION_DAYS) {
			const { key } = isoWeekInfo(date);
			if (!existsSync(join(MEMORY_DIR, "daily", "weekly", `${key}.md`))) continue;
			const rel = `daily/${name}`;
			const abs = join(MEMORY_DIR, "daily", name);
			if (dryRun) report.push(`daily ${name} (age ${ageDays(date)}d, hits ${hitsFor(ledger, rel)}) -> trash`);
			else {
				moveToTrash(abs, rel, `daily >10d, week ${key} frozen`, hitsFor(ledger, rel));
				report.push(`daily ${name} -> trash`);
			}
		}
	}

	// Sessions: >10d old and 0 resume usage, never the current session.
	for (const f of listSessionFiles()) {
		if (current && f.path === current) continue;
		if (ageDaysFromMtime(f.mtimeMs) > SESSION_RETENTION_DAYS) {
			const key = f.path.split("/").pop()!;
			if (hitsFor(ledger, key) === 0) {
				const rel = `sessions/${f.path.slice(SESSIONS_DIR.length + 1)}`;
				if (dryRun) report.push(`session ${key} (age ${ageDaysFromMtime(f.mtimeMs)}d, hits 0) -> trash`);
				else {
					moveToTrash(f.path, rel, "session >10d, 0 usage", 0);
					report.push(`session ${key} -> trash`);
				}
			}
		}
	}

	for (const p of purgeTrash(dryRun)) report.push(`trash purge: ${p}`);
	return report;
}

function resolveCurrentModel(ctx: ExtensionContext): ExtensionContext["model"] | null {
	// Use the currently running model (whatever provider is active).
	// Only fall back to the local llamacpp/NIXA if there is no current model.
	if (ctx.model) return ctx.model;
	const registry = ctx.modelRegistry as ExtensionContext["modelRegistry"] & {
		find?: (provider: string, modelId: string) => ExtensionContext["model"];
	};
	return registry.find?.(LOCAL_PROVIDER, LOCAL_MODEL) ?? null;
}

async function callModel(
	ctx: ExtensionContext,
	systemPrompt: string,
	userText: string,
): Promise<string | null> {
	const model = resolveCurrentModel(ctx);
	if (!model) {
		ctx.ui.notify(
			"memory-maintain: no current model available; freeze aborted, raw files retained",
			"warning",
		);
		return null;
	}
	try {
		const response = await ctx.modelRegistry.complete(
			model,
			{
				systemPrompt,
				messages: [
					{
						role: "user" as const,
						content: [{ type: "text" as const, text: userText }],
						timestamp: Date.now(),
					},
				],
			},
			{ maxTokens: 8192 },
		);
		const text = response.content
			.filter((c): c is { type: "text"; text: string } => c.type === "text")
			.map((c) => c.text)
			.join("\n")
			.trim();
		return text || null;
	} catch (err) {
		ctx.ui.notify(`memory-maintain: model call failed: ${err instanceof Error ? err.message : String(err)}`, "error");
		return null;
	}
}

function truncate(text: string, max: number): string {
	return text.length > max ? text.slice(0, max) + "\n…[truncated]" : text;
}

const WEEKLY_SYSTEM = `You compress a week of daily memory logs into a frozen weekly record.
Rules:
- One entry per substantive problem. Skip trivia, greetings, and routine tasks.
- Severity is 0-100, primarily from the recall hit count given per file:
  0 hits = 10-30, 1-2 hits = 40-60, 3-5 hits = 70-85, 6+ hits = 90-100.
  Adjust down for trivial/one-off issues; never inflate for eloquence.
- "Working path" = the path that resolved it, in order.
- "Failed attempts" = each failed path, one line each, with why it failed.
  If the reason is unknown, write exactly: "wrong way" — do not invent a reason.
- "Verification" = how the fix was confirmed; write "none recorded" if absent.
- Never invent facts not present in the logs. Output only the freeze file.`;

async function freezeWeek(ctx: ExtensionContext, weekKey: string, files: string[], dryRun: boolean): Promise<string> {
	const info = isoWeekInfo(files[0].slice(0, 10));
	const ledger = loadLedger();
	const existing = join(MEMORY_DIR, "daily", "weekly", `${weekKey}.md`);
	if (existsSync(existing)) return `weekly ${weekKey} already frozen, skipping`;

	const promptParts = files.map((name) => {
		const content = readFileSync(join(MEMORY_DIR, "daily", name), "utf8");
		return `### ${name} (recall hits: ${hitsFor(ledger, `daily/${name}`)})\n${truncate(content, 8000)}`;
	});

	const userText = `Freeze the following daily logs for week ${weekKey} (${info.monday} .. ${info.sunday}).

Format exactly:
# Weekly freeze — ${weekKey} (${info.monday} .. ${info.sunday})

## Problem: <short title>
- Severity: <0-100>/100 (recall hits: <n>)
- Working path: <...>
- Failed attempts:
  - tried X → failed because Y
  - tried Z → wrong way
- Verification: <...>

If there are no substantive problems, output only:
# Weekly freeze — ${weekKey} (${info.monday} .. ${info.sunday})

No substantive problems this week.

Logs:
${promptParts.join("\n\n")}`;

	const output = await callModel(ctx, WEEKLY_SYSTEM, userText);
	if (!output) return `weekly ${weekKey}: model call failed (see error notification); raw files retained`;
	if (!output.includes("## Problem:") && !output.includes("No substantive problems")) {
		return `weekly ${weekKey}: freeze failed verification; raw files retained`;
	}
	if (dryRun) return `weekly ${weekKey}: would freeze ${files.length} daily file(s)`;
	mkdirSync(join(MEMORY_DIR, "daily", "weekly"), { recursive: true });
	writeFileSync(existing, output + "\n");
	const failures: string[] = [];
	for (const name of files) {
		try {
			moveToTrash(join(MEMORY_DIR, "daily", name), `daily/${name}`, `weekly freeze ${weekKey}`, hitsFor(ledger, `daily/${name}`));
		} catch (err) {
			failures.push(`${name}: ${err instanceof Error ? err.message : String(err)}`);
		}
	}
	return failures.length
		? `weekly ${weekKey} frozen, but ${failures.length} file(s) failed to move: ${failures.join("; ")}`
		: `weekly ${weekKey} frozen from ${files.length} daily file(s) -> trash`;
}

function pendingWeeks(): { key: string; files: string[] }[] {
	const byWeek = new Map<string, string[]>();
	for (const name of listDailyFiles()) {
		const { key } = isoWeekInfo(name.slice(0, 10));
		byWeek.set(key, [...(byWeek.get(key) ?? []), name]);
	}
	const out: { key: string; files: string[] }[] = [];
	for (const [key, files] of byWeek) {
		const { sunday } = isoWeekInfo(files[0].slice(0, 10));
		if (ageDays(sunday) >= FREEZE_MIN_AGE_DAYS && !existsSync(join(MEMORY_DIR, "daily", "weekly", `${key}.md`))) {
			out.push({ key, files });
		}
	}
	return out.sort((a, b) => a.key.localeCompare(b.key));
}

const MONTHLY_SYSTEM = `You compact four weekly memory freezes into one monthly record.
Rules:
- Keep only problems with severity >= ${MONTHLY_MIN_SEVERITY}/100. Drop everything below.
- Sort by severity, highest first.
- Each kept problem is exactly 3 lines:
  **Severity X/100** — <problem>. Working path: <...>. Failed: <...>.
- Never invent facts. Output only the monthly file.`;

async function compactMonth(ctx: ExtensionContext, month: string, weeklyFiles: string[], dryRun: boolean): Promise<string> {
	const existing = join(MEMORY_DIR, "daily", "monthly", `${month}.md`);
	if (existsSync(existing)) return `monthly ${month} already exists, skipping`;
	const contents = weeklyFiles.map((name) => `### ${name}\n${readFileSync(join(MEMORY_DIR, "daily", "weekly", name), "utf8")}`);
	const output = await callModel(
		ctx,
		MONTHLY_SYSTEM,
		`Compact these weekly freezes into monthly ${month}:\n\n${contents.join("\n\n")}`,
	);
	if (!output || !/\*\*Severity \d+\/100\*\*/.test(output)) return `monthly ${month}: compaction failed verification; weekly files retained`;
	if (dryRun) return `monthly ${month}: would compact ${weeklyFiles.length} weekly file(s)`;
	mkdirSync(join(MEMORY_DIR, "daily", "monthly"), { recursive: true });
	writeFileSync(existing, output + "\n");
	const failures: string[] = [];
	for (const name of weeklyFiles) {
		try {
			moveToTrash(join(MEMORY_DIR, "daily", "weekly", name), `daily/weekly/${name}`, `monthly compaction ${month}`, 0);
		} catch (err) {
			failures.push(`${name}: ${err instanceof Error ? err.message : String(err)}`);
		}
	}
	return failures.length
		? `monthly ${month} compacted, but ${failures.length} weekly file(s) failed to move: ${failures.join("; ")}`
		: `monthly ${month} compacted from ${weeklyFiles.length} weekly file(s) -> trash`;
}

function pendingMonths(): { month: string; weeklyFiles: string[] }[] {
	const byMonth = new Map<string, string[]>();
	for (const name of listFiles(join(MEMORY_DIR, "daily", "weekly"), /^\d{4}-W\d{2}\.md$/)) {
		// Attribute a week to the month of its Thursday (ISO convention),
		// not its Monday, so a month never collects a 6th week at year bounds.
		const weekThursday = weekThursdayFromKey(name.slice(0, 9));
		const month = weekThursday.slice(0, 7);
		byMonth.set(month, [...(byMonth.get(month) ?? []), name]);
	}
	const out: { month: string; weeklyFiles: string[] }[] = [];
	for (const [month, files] of byMonth) {
		if (files.length >= 4 && !existsSync(join(MEMORY_DIR, "daily", "monthly", `${month}.md`))) {
			out.push({ month, weeklyFiles: files });
		}
	}
	return out.sort((a, b) => a.month.localeCompare(b.month));
}

function weekThursdayFromKey(key: string): string {
	// key like 2026-W51; returns the Thursday of that ISO week.
	const [yearStr, weekStr] = key.split("-W");
	const year = Number(yearStr);
	const week = Number(weekStr);
	const jan4 = new Date(year, 0, 4);
	const dow = jan4.getDay() || 7;
	const mondayJan4 = new Date(jan4);
	mondayJan4.setDate(jan4.getDate() - dow + 1);
	const monday = new Date(mondayJan4);
	monday.setDate(mondayJan4.getDate() + (week - 1) * 7);
	const thursday = new Date(monday);
	thursday.setDate(monday.getDate() + 3);
	return todayStr(thursday);
}

const VITAL_SYSTEM = `You review a monthly memory record and list only items VITAL for long-term memory.
VITAL means: severity >= ${VITAL_MIN_SEVERITY}/100, recurring across months, or an explicit decision,
preference, rule, or permission. Exclude one-offs and routine fixes.
Output one line per vital item, exactly:
- <one-line fact> → details: daily/monthly/<YYYY-MM>.md
Output only those lines. If nothing is vital, output: (nothing vital)`;

async function proposeVital(ctx: ExtensionContext, dryRun: boolean): Promise<string> {
	const months = listFiles(join(MEMORY_DIR, "daily", "monthly"), /^\d{4}-\d{2}\.md$/);
	if (months.length < 2) return `vital: only ${months.length} monthly file(s); need 2`;
	const oldestFile = months[0];
	const oldest = oldestFile.replace(/\.md$/, "");
	const proposalPath = join(PROPOSALS_DIR, `vital-${oldest}.txt`);
	if (existsSync(proposalPath)) return `vital proposal for ${oldest} already exists; awaiting approval`;
	const content = readFileSync(join(MEMORY_DIR, "daily", "monthly", oldestFile), "utf8");
	const output = await callModel(
		ctx,
		VITAL_SYSTEM,
		`Review monthly ${oldest}:\n\n${truncate(content, 12000)}\n\nOutput one line per vital item, exactly:\n- <one-line fact> → details: daily/monthly/${oldest}.md`,
	);
	// A model failure must not be recorded as "nothing vital" — that would
	// permanently mark the month reviewed without ever reviewing it.
	if (!output) return `vital: model call failed; no proposal written for ${oldest}`;
	if (output.trim() === "(nothing vital)" || !output.includes("→ details:")) {
		if (dryRun) return `vital: ${oldest} would yield no proposal`;
		// Still record an empty decision so we do not re-propose every run.
		mkdirSync(PROPOSALS_DIR, { recursive: true });
		writeFileSync(proposalPath, "(nothing vital)\n");
		return `vital: nothing vital in ${oldest}; recorded empty proposal`;
	}
	if (dryRun) return `vital: ${oldest} would produce a proposal (${output.split("\n").length} lines)`;
	mkdirSync(PROPOSALS_DIR, { recursive: true });
	writeFileSync(proposalPath, output + "\n");
	return `vital proposal written: ${proposalPath} (approve with /memory-maintain approve ${oldest})`;
}

function runQmdUpdate(): void {
	try {
		execSync("qmd update", { stdio: "ignore" });
	} catch {
		/* qmd absent or failed; non-fatal */
	}
}

async function approveVital(ctx: ExtensionContext, month: string): Promise<string> {
	const proposalPath = join(PROPOSALS_DIR, `vital-${month}.txt`);
	if (!existsSync(proposalPath)) return `no vital proposal for ${month}`;
	const lines = readFileSync(proposalPath, "utf8")
		.split("\n")
		.map((l) => l.trim())
		.filter((l) => l.startsWith("- "));
	if (!lines.length) {
		rmSync(proposalPath);
		return `proposal for ${month} was empty; discarded`;
	}
	const monthlyPath = join(MEMORY_DIR, "daily", "monthly", `${month}.md`);
	if (!existsSync(monthlyPath)) return `monthly ${month} not found (already approved?); proposal kept`;
	const ok = await ctx.ui.confirm(
		"Distill vitals?",
		`Distill ${lines.length} vital item(s) from ${month} into MEMORY.md and trash the monthly file?`,
	);
	if (!ok) return `vital approval for ${month} cancelled`;
	// Dedup-safe: if the heading is already present, do not append duplicate
	// lines, so a retry after a partial failure is idempotent.
	const memoryPath = join(MEMORY_DIR, "MEMORY.md");
	const heading = `## Distilled vitals (${month})`;
	const current = existsSync(memoryPath) ? readFileSync(memoryPath, "utf8") : "";
	if (!current.includes(heading)) {
		writeFileSync(memoryPath, current + `\n${heading}\n${lines.join("\n")}\n`);
	}
	moveToTrash(monthlyPath, `daily/monthly/${month}.md`, `vital approved ${month}`, 0);
	rmSync(proposalPath);
	return `distilled ${lines.length} vital item(s) from ${month} into MEMORY.md; monthly -> trash`;
}

export default function (pi: ExtensionAPI) {
	pi.on("session_start", async (event, ctx) => {
		// Resume/fork = usage of that session file.
		if (event.reason === "resume" || event.reason === "fork") {
			const path = currentSessionPath(ctx);
			if (path) recordUsage(path.split("/").pop()!);
		}
		try {
			const report = prune(ctx, false);
			if (report.length) {
				ctx.ui.notify(`memory-maintain: pruned ${report.length} item(s)`, "info");
				runQmdUpdate();
			}
		} catch (err) {
			ctx.ui.notify(`memory-maintain: prune failed: ${err instanceof Error ? err.message : String(err)}`, "error");
		}
	});

	pi.on("tool_result", async (event, ctx) => {
		if (event.toolName !== "memory_search" && event.toolName !== "memory_read") return;
		const text = event.content
			.filter((c): c is { type: "text"; text: string } => c.type === "text")
			.map((c) => c.text)
			.join("\n");
		const seen = new Set<string>();
		for (const m of text.matchAll(/(?:daily|weekly|monthly)\/[0-9A-Za-z._-]+\.md/g)) {
			if (!seen.has(m[0])) {
				seen.add(m[0]);
				recordUsage(m[0]);
			}
		}
	});

	pi.registerCommand("memory-maintain", {
		description: "Prune, freeze weekly, compact monthly, propose vitals (dry-run, status, approve <YYYY-MM>)",
		handler: async (args, ctx) => {
			const parts = args.trim().split(/\s+/).filter(Boolean);
			if (parts[0] === "status") {
				const ledger = loadLedger();
				const lines = [
					`ledger entries: ${Object.keys(ledger.entries).length}`,
					`pending weeks: ${pendingWeeks().map((w) => w.key).join(", ") || "none"}`,
					`pending months: ${pendingMonths().map((m) => m.month).join(", ") || "none"}`,
					`monthly files: ${listFiles(join(MEMORY_DIR, "daily", "monthly"), /^\d{4}-\d{2}\.md$/).join(", ") || "none"}`,
					`trash: ${existsSync(TRASH_DIR) ? readdirSync(TRASH_DIR).join(", ") : "empty"}`,
				];
				ctx.ui.notify(lines.join("\n"), "info");
				return;
			}
			if (parts[0] === "test-model") {
				const model = resolveCurrentModel(ctx);
				if (!model) {
					ctx.ui.notify("memory-maintain test-model: no current model resolved", "error");
					return;
				}
				const text = await callModel(ctx, "You are a test.", "Reply with exactly: OK");
				if (text) ctx.ui.notify(`memory-maintain test-model: OK — ${truncate(text, 200)}`, "info");
				else ctx.ui.notify("memory-maintain test-model: model call failed (see error notification)", "error");
				return;
			}
			if (parts[0] === "approve") {
				if (!parts[1]) {
					ctx.ui.notify("usage: /memory-maintain approve <YYYY-MM>", "warning");
					return;
				}
				ctx.ui.notify(await approveVital(ctx, parts[1]), "info");
				runQmdUpdate();
				return;
			}
			const dryRun = parts[0] === "dry-run";
			const report: string[] = [];
			try {
				// Freeze first, then prune: a freeze must see the full file set.
				for (const week of pendingWeeks()) {
					report.push(await freezeWeek(ctx, week.key, week.files, dryRun));
				}
				for (const m of pendingMonths()) {
					report.push(await compactMonth(ctx, m.month, m.weeklyFiles, dryRun));
				}
				report.push(...prune(ctx, dryRun));
				report.push(await proposeVital(ctx, dryRun));
				if (!dryRun) runQmdUpdate();
				ctx.ui.notify(
					`${dryRun ? "memory-maintain dry-run" : "memory-maintain"}:\n${report.join("\n") || "(nothing to do)"}`,
					"info",
				);
			} catch (err) {
				ctx.ui.notify(`memory-maintain failed: ${err instanceof Error ? err.message : String(err)}`, "error");
			}
		},
	});
}
