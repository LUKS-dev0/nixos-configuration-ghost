{ pkgs, lib, config, ... }:

let
  cfg = config.modules.terminal.ncmpcpp;
in
{
  options.modules.terminal.ncmpcpp = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable ncmpcpp";
    };
  };
  config = lib.mkIf cfg.enable {
  programs.ncmpcpp = {
    enable = true;

    # Options that HM natively handles or passes directly to the config file
    settings = {
      # --- Connection ---
      mpd_host = "127.0.0.1";
      mpd_port = "6600";
      ncmpcpp_directory = "~/.config/ncmpcpp";

      visualizer_data_source = "/tmp/mpd.fifo";
      visualizer_output_name = "my_fifo";
      visualizer_in_stereo = "yes";
      visualizer_type = "wave_filled";
      visualizer_look = "〤|";
      # For wave_filled — grayscale gradient, bright -> dim
      visualizer_color = "255,253,251,249,247,245,243,241,239";

      # --- UI Settings ---
      user_interface = "alternative";
      header_visibility = "yes";
      statusbar_visibility = "yes";
      titles_visibility = "no";
      autocenter_mode = "yes";
      centered_cursor = "yes";
      playlist_show_mpd_host = "no";
      playlist_show_remaining_time = "no";
      media_library_primary_tag = "artist";
      follow_now_playing_lyrics = "yes";
      fetch_lyrics_for_current_song_in_background = "yes";
      clock_display_seconds = "no";

      # --- Progress Bar ---
      progressbar_look = "━━━";
      progressbar_color = "240";
      progressbar_elapsed_color = "255:b";

      # --- Colors & Highlights ---
      colors_enabled = "yes";

      # Main text colors — grayscale hierarchy
      main_window_color = "250";
      header_window_color = "253";
      statusbar_color = "247";
      statusbar_time_color = "255:b";
      volume_color = "253";
      state_line_color = "244";
      alternative_ui_separator_color = "240";
      window_border_color = "238";

      current_item_prefix = "$i$b$(255)";
      current_item_suffix = "$/i$/b$(250)";

      # Status and Alerts
      empty_tag_color = "238";
      state_flags_color = "246";

      # --- Song List Format ---
      song_list_format = "{$b$(244)%a$/b}{$(255) | }{$(252)%t}$R{$(238)%l}";
      song_status_format = "{{%a{ \"%b\"{ (%y)}} - }{%t}}|{%f}";

      alternative_header_first_line_format = "$b$(253)$aqqu$/a$9 {%t}|{%f} $(253)$atqq$/a$9$b";
      alternative_header_second_line_format = "{$(255) <━━━━━━━━━━━|}  {$(251)$b%a$/b$9} {{$(255)——} $(247)%b$9}  {$(255)|━━━━━━━━━━━>}";

      playlist_editor_column_width_ratio = "1:1";

      song_columns_list_format = "(40)[253]{a} (25)[247]{b} (35)[250]{t|f:Title} %R(4f)[244]{l}";
    };
  };
  };
}
