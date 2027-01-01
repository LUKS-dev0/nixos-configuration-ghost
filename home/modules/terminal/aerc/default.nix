{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.modules.terminal.aerc;
in {
  options.modules.terminal.aerc = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable terminal programs without confs";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.aerc = {
      enable = true;
      extraConfig.general.unsafe-accounts-conf = true;
      extraConfig.ui = {
        sidebar-width = 25;
        sort = "-r date";
      };
      extraConfig = {
        folders = {
          inbox = "01-Inbox";
          sent = "02-Sent";
          drafts = "03-Drafts";
          archive = "04-Archive";
          Archive = "04-Archive";
          Trash = "05-Trash";
          trash = "06-Trash";
        };
        filters = {
          "text/html" = "html";
          "text/plain" = "cat";
        };
      };
      extraBinds = {
        # Global bindings (no section) — tab management
        global = {
          "<C-p>" = ":prev-tab<enter>";
          "<C-PgUp>" = ":prev-tab<enter>";
          "<C-n>" = ":next-tab<enter>";
          "<C-PgDn>" = ":next-tab<enter>";
          "\\[t" = ":prev-tab<enter>";
          "\\]t" = ":next-tab<enter>";
          "<C-t>" = ":term<enter>";
          "?" = ":help keys<enter>";
          "<C-c>" = ":prompt 'Quit?' quit<enter>";
          "<C-q>" = ":prompt 'Quit?' quit<enter>";
          "<C-z>" = ":suspend<enter>";
        };
        messages = {
          # movement
          "j" = ":next<enter>";
          "<Down>" = ":next<enter>";
          "<C-d>" = ":next 50%<enter>";
          "<PgDn>" = ":next 100%<enter>";
          "k" = ":prev<enter>";
          "<Up>" = ":prev<enter>";
          "<C-u>" = ":prev 50%<enter>";
          "<C-b>" = ":prev 100%<enter>";
          "<PgUp>" = ":prev 100%<enter>";
          "g" = ":select 0<enter>";
          "G" = ":select -1<enter>";
          # folders
          "J" = ":next-folder<enter>";
          "<C-Down>" = ":next-folder<enter>";
          "K" = ":prev-folder<enter>";
          "<C-Up>" = ":prev-folder<enter>";
          "H" = ":collapse-folder<enter>";
          "<C-Left>" = ":collapse-folder<enter>";
          "L" = ":expand-folder<enter>";
          "<C-Right>" = ":expand-folder<enter>";
          "tf" = ":toggle-folder<enter>";
          # marking
          "v" = ":mark -t<enter>";
          "<Space>" = ":mark -t<enter>:next<enter>";
          "V" = ":mark -v<enter>";
          # threads
          "T" = ":toggle-threads<enter>";
          "zc" = ":fold<enter>";
          "zo" = ":unfold<enter>";
          "za" = ":fold -t<enter>";
          "zM" = ":fold -a<enter>";
          "zR" = ":unfold -a<enter>";
          "<tab>" = ":fold -t<enter>";
          # alignment
          "zz" = ":align center<enter>";
          "zt" = ":align top<enter>";
          "zb" = ":align bottom<enter>";
          # open / delete
          "<Enter>" = ":view<enter>";
          "D" = ":delete<enter>";
          # compose / reply
          "C" = ":compose<enter>";
          "m" = ":compose<enter>";
          "b" = ":bounce<space>";
          "rr" = ":reply -a<enter>";
          "rq" = ":reply -aq<enter>";
          "Rr" = ":reply<enter>";
          "Rq" = ":reply -q<enter>";
          # misc commands
          "c" = ":cf<space>";
          "$" = ":term<space>";
          "!" = ":term<space>";
          "|" = ":pipe<space>";
          # search / filter
          "/" = ":search<space>";
          "n" = ":next-result<enter>";
          "N" = ":prev-result<enter>";
          "<Esc>" = ":clear<enter>";
          # splits
          "s" = ":split<enter>";
          "S" = ":vsplit<enter>";
          # patch view
          "pl" = ":patch list<enter>";
          "pa" = ":patch apply <tab>";
          "pd" = ":patch drop <tab>";
          "pb" = ":patch rebase<enter>";
          "pt" = ":patch term<enter>";
          "ps" = ":patch switch <tab>";

          # > Added customizations
          # General use
          "q" = ":quit<enter>";
          "f" = ":flag -x flagged -t<enter>";

          # Filters
          "<C-f>f" = ":filter from:";
          "<C-f>t" = ":filter to:";
          "<C-f>r" = ":filter -r<enter>";
          "<C-f>u" = ":filter -u<enter>";
          "<C-f>!" = ":filter -x flagged<enter>";
          "<C-f>c" = ":filter<enter>";

          # Moving (in case of 'd' moving to Trash)
          "d" = ":move 06-Trash<enter>";
          "<C-m>i" = ":move 01-Inbox<enter>";
          "a" = ":move 04-Archive<enter>";
          "<C-m>s" = ":move 05-Spam<enter>";
          "<C-m>t" = ":move 06-Trash<enter>";
        };
        "messages:folder=Drafts" = {
          "<Enter>" = ":recall<enter>";
        };
        view = {
          "/" = ":toggle-key-passthrough<enter>/";
          "q" = ":close<enter>";
          "O" = ":open<enter>";
          "o" = ":open<enter>";
          "S" = ":save<space>";
          "|" = ":pipe<space>";
          "D" = ":delete<enter>";
          "A" = ":archive flat<enter>";
          "<C-y>" = ":copy-link <space>";
          "<C-l>" = ":open-link <space>";
          "f" = ":forward<enter>";
          "rr" = ":reply -a<enter>";
          "rq" = ":reply -aq<enter>";
          "Rr" = ":reply<enter>";
          "Rq" = ":reply -q<enter>";
          "H" = ":toggle-headers<enter>";
          "<C-k>" = ":prev-part<enter>";
          "<C-Up>" = ":prev-part<enter>";
          "<C-j>" = ":next-part<enter>";
          "<C-Down>" = ":next-part<enter>";
          "J" = ":next<enter>";
          "<C-Right>" = ":next<enter>";
          "K" = ":prev<enter>";
          "<C-Left>" = ":prev<enter>";
        };
        "view::passthrough" = {
          "$noinherit" = true;
          "$ex" = "<C-x>";
          "<Esc>" = ":toggle-key-passthrough<enter>";
        };
        compose = {
          "$noinherit" = true;
          "$ex" = "<C-x>";
          "$complete" = "<C-o>";
          "<C-k>" = ":prev-field<enter>";
          "<C-Up>" = ":prev-field<enter>";
          "<C-j>" = ":next-field<enter>";
          "<C-Down>" = ":next-field<enter>";
          "<A-p>" = ":switch-account -p<enter>";
          "<A-n>" = ":switch-account -n<enter>";
          "<tab>" = ":next-field<enter>";
          "<backtab>" = ":prev-field<enter>";
          "<C-p>" = ":prev-tab<enter>";
          "<C-PgUp>" = ":prev-tab<enter>";
          "<C-n>" = ":next-tab<enter>";
          "<C-PgDn>" = ":next-tab<enter>";
        };
        "compose::editor" = {
          "$noinherit" = true;
          "$ex" = "<C-x>";
          "<C-k>" = ":prev-field<enter>";
          "<C-Up>" = ":prev-field<enter>";
          "<C-j>" = ":next-field<enter>";
          "<C-Down>" = ":next-field<enter>";
          "<C-p>" = ":prev-tab<enter>";
          "<C-PgUp>" = ":prev-tab<enter>";
          "<C-n>" = ":next-tab<enter>";
          "<C-PgDn>" = ":next-tab<enter>";
        };
        "compose::review" = {
          "y" = ":send<enter>";
          "n" = ":abort<enter>";
          "s" = ":sign<enter>";
          "x" = ":encrypt<enter>";
          "v" = ":preview<enter>";
          "p" = ":postpone<enter>";
          "q" = ":choose -o d discard abort -o p postpone postpone<enter>";
          "e" = ":edit<enter>";
          "a" = ":attach<space>";
          "d" = ":detach<space>";
        };
        terminal = {
          "$noinherit" = true;
          "$ex" = "<C-x>";
          "<C-p>" = ":prev-tab<enter>";
          "<C-n>" = ":next-tab<enter>";
          "<C-PgUp>" = ":prev-tab<enter>";
          "<C-PgDn>" = ":next-tab<enter>";
        };
      };
    };

    home.packages = with pkgs; [
      w3m
    ];

    programs = {
      mbsync.enable = true;
      notmuch.enable = true;
    };

    accounts.email.accounts = {
      "Personal" = {
        primary = true;
        address = "user@example.com";
        realName = "User";
        userName = "user@example.com";
        # imap/smtp stay on the Proton Bridge (localhost);
        # aerc reads via notmuch (local), sends via Bridge SMTP.
        imap = {
          host = "127.0.0.1";
          port = 1143;
          tls.enable = false; # localhost Bridge, TLS handled by the client-facing cert setup
        };
        smtp = {
          host = "127.0.0.1";
          port = 1025;
          tls.useStartTls = true;
        };
        passwordCommand = "cat /home/user/.secrets/mail/proton";
        maildir.path = "Personal";

        # Typed HM option (inbox/sent/drafts/trash only — no archive/spam here).
        # Drives copy-to / default / postpone in accounts.conf. Defaults were
        # "Sent"/"Inbox"/"Drafts", which created stray folders since the real
        # maildirs are the numbered ones below. Archive lives in
        # programs.aerc.extraConfig.folders instead (that's what :archive reads).
        folders = {
          inbox = "01-Inbox";
          sent = "02-Sent";
          drafts = "03-Drafts";
          trash = "06-Trash";
        };

        mbsync = {
          enable = true;
          create = "maildir";
          remove = "both";
          expunge = "both";
          subFolders = "Verbatim";
          groups = {
            proton = {
              channels = {
                inbox = {
                  farPattern = "INBOX";
                  nearPattern = "01-Inbox";
                };
                sent = {
                  farPattern = "Sent";
                  nearPattern = "02-Sent";
                };
                drafts = {
                  farPattern = "Drafts";
                  nearPattern = "03-Drafts";
                };
                archive = {
                  farPattern = "Archive";
                  nearPattern = "04-Archive";
                };
                spam = {
                  farPattern = "Spam";
                  nearPattern = "05-Spam";
                };
                trash = {
                  farPattern = "Trash";
                  nearPattern = "06-Trash";
                };
              };
            };
          };
        };

        notmuch.enable = true;
        aerc.enable = true;
      };
    };

    # Periodic local mail sync: mbsync pull + notmuch index
    systemd.user = {
      services.mail-sync = {
        Unit.Description = "Sync Proton mail to local Maildir and index with notmuch";
        Service = {
          Type = "oneshot";
          ExecStart = let
            syncScript = pkgs.writeShellScript "mail-sync" ''
              ${pkgs.isync}/bin/mbsync -a
              ${pkgs.notmuch}/bin/notmuch new
            '';
          in "${syncScript}";
        };
      };

      timers.mail-sync = {
        Unit.Description = "Periodic Proton mail sync";
        Timer = {
          # every-minute polls caused Proton Bridge IMAP "too many login attempts"
          OnCalendar = "*:0/5";
          Persistent = true;
          Unit = "mail-sync.service";
        };
        Install.WantedBy = ["timers.target"];
      };
    };
  };
}
