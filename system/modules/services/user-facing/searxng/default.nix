{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.sys.services."user-facing".searxng;

  # Stock SearXNG static files + our desktop theme appended to the compiled CSS
  searxCustomStatic = pkgs.runCommand "searxng-custom-static" {} ''
    cp -r ${pkgs.searxng}/lib/python3*/site-packages/searx/static $out
    chmod -R u+w $out
    cat ${../../../../resources/searxng/theme.css} >> $out/themes/simple/sxng-ltr.min.css
    cat ${../../../../resources/searxng/theme.css} >> $out/themes/simple/sxng-rtl.min.css
    cp ${../../../../resources/searxng/img}/favicon.svg \
       ${../../../../resources/searxng/img}/searxng.svg \
       $out/themes/simple/img/
    cp ${../../../../resources/searxng/img}/favicon.png \
       ${../../../../resources/searxng/img}/searxng.png \
       ${../../../../resources/searxng/img}/192.png \
       ${../../../../resources/searxng/img}/512.png \
       $out/themes/simple/img/
  '';

  # Stock templates with branding patched: snowflake wordmark + "Noctua" title.
  # ui.templates_path REPLACES the template folder, so this must be a full copy.
  searxCustomTemplates = pkgs.runCommand "searxng-custom-templates" {} ''
    cp -r ${pkgs.searxng}/lib/python3*/site-packages/searx/templates $out
    chmod -R u+w $out
    cp ${../../../../resources/searxng/img/searxng.svg} $out/simple/searxng-wordmark.min.svg
    substituteInPlace $out/simple/index.html \
      --replace-fail '<h1>SearXNG</h1>' '<h1>Noctua</h1>'
  '';
in {
  options.sys.services."user-facing".searxng = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable SearXNG";
    };
  };

  config = lib.mkIf (cfg.enable && config.sys.services."user-facing".enable && config.sys.services.enable) {
    # Make the container's domain resolve on the host. TLS terminates at the
    # host nginx reverse proxy (see networking/reverse-proxy).
    networking.hosts = {
      "127.0.0.1" = ["noctua.internal.lan"];
    };

    containers.searxng = {
      autoStart = true;
      privateNetwork = false;

      bindMounts = {
        "/run/secrets/searxng.env" = {
          hostPath = "/home/user/.searxng.env";
          isReadOnly = true;
        };
      };

      config = {...}: {
        networking.nameservers = ["9.9.9.9"];
        services.searx = {
          enable = true;
          package = pkgs.searxng;
          domain = "noctua.internal.lan";
          environmentFile = "/run/secrets/searxng.env";
          redisCreateLocally = true;

          # PRO FIX: Let NixOS handle the uWSGI/Nginx socket linking automatically
          configureNginx = true;
          configureUwsgi = true;

          limiterSettings = {
            real_ip = {
              x_for = 1;
              ipv4_prefix = 32;
              ipv6_prefix = 56;
            };
            botdetection = {
              ip_limit = {
                filter_link_local = true;
                link_token = true;
              };
            };
          };

          settings = {
            general = {
              debug = false;
              instance_name = "Noctua";
              donation_url = false;
              contact_url = false;
              privacypolicy_url = false;
              enable_metrics = false;
            };
            ui = {
              static_use_hash = true;
              templates_path = "${searxCustomTemplates}";
              default_locale = "en";
              query_in_title = true;
              infinite_scroll = true;
              center_alignment = false;
              theme_args.simple_style = "black";
              search_on_category_select = false;
              hotkeys = "vim";
            };
            search = {
              safe_search = 0;
              autocomplete_min = 2;
              autocomplete = "duckduckgo";
              ban_time_on_fail = 5;
              max_ban_time_on_fail = 120;
            };
            server = {
              # External URL is HTTPS (host reverse proxy terminates TLS)
              base_url = lib.mkForce "https://noctua.internal.lan/";
              secret_key = "@SEARXNG_SECRET@";
              limiter = true;
              public_instance = false;
              image_proxy = true;
              method = "GET";
            };
            outgoing = {
              request_timeout = 3.0;
              max_request_timeout = 10.0;
              pool_connections = 100;
              pool_maxsize = 20;
              enable_http2 = true;
            };
            enabled_plugins = [
              "Basic Calculator"
              "Hash plugin"
              "Tor check plugin"
              "Open Access DOI rewrite"
              "Hostnames plugin"
              "Unit converter plugin"
              "Tracker URL remover"
            ];

            # Engines list remains exactly as corrected previously (omitted here for brevity, keep your full list)
            engines = [
              {
                name = "duckduckgo";
                disabled = false;
              }
              {
                name = "wikipedia";
                disabled = true;
              }
              {
                name = "google";
                disabled = true; # flaky upstream, aggregation covers it
              }
              {
                name = "brave";
                disabled = false;
              }
              {
                name = "bing";
                disabled = true;
              }
              {
                name = "mojeek";
                disabled = false;
              }
              {
                name = "mwmbl";
                disabled = true;
              }
              {
                name = "qwant";
                disabled = false;
              }
              {
                name = "crowdview";
                disabled = true;
              }
              {
                name = "curlie";
                disabled = false;
              }

              {
                name = "ddg definitions";
                disabled = true;
                weight = 2.0;
              }
              {
                name = "wikibooks";
                disabled = true;
              }
              {
                name = "wikidata";
                disabled = true;
              }
              {
                name = "wikiquote";
                disabled = true;
              }
              {
                name = "wikisource";
                disabled = true;
              }
              {
                name = "wikispecies";
                disabled = true;
              }
              {
                name = "wikiversity";
                disabled = true;
              }
              {
                name = "wikivoyage";
                disabled = true;
              }
              {
                name = "currency";
                disabled = true;
              }
              {
                name = "dictzone";
                disabled = true;
              }
              {
                name = "lingva";
                disabled = true;
              }

              {
                name = "bing images";
                disabled = true;
              }
              {
                name = "brave.images";
                disabled = false;
              }
              {
                name = "duckduckgo images";
                disabled = false;
              }
              {
                name = "google images";
                disabled = true;
              }
              {
                name = "qwant images";
                disabled = true;
              }
              {
                name = "1x";
                disabled = true;
              }
              {
                name = "artic";
                disabled = true;
              }
              {
                name = "deviantart";
                disabled = false;
              }
              {
                name = "flickr";
                disabled = true;
              }
              {
                name = "imgur";
                disabled = false;
              }
              {
                name = "library of congress";
                disabled = true;
              }
              {
                name = "material icons";
                disabled = true;
              }
              {
                name = "openverse";
                disabled = true;
              }
              {
                name = "pinterest";
                disabled = true;
              }
              {
                name = "svgrepo";
                disabled = false;
              }
              {
                name = "unsplash";
                disabled = false;
              }
              {
                name = "wallhaven";
                disabled = false;
              }
              {
                name = "wikicommons.images";
                disabled = true;
              }
              {
                name = "yacy images";
                disabled = true;
              }

              {
                name = "bing videos";
                disabled = true;
              }
              {
                name = "brave.videos";
                disabled = false;
              }
              {
                name = "duckduckgo videos";
                disabled = false;
              }
              {
                name = "google videos";
                disabled = true;
              }
              {
                name = "qwant videos";
                disabled = true;
              }
              {
                name = "dailymotion";
                disabled = true;
              }
              {
                name = "google play movies";
                disabled = true;
              }
              {
                name = "invidious";
                disabled = true;
              }
              {
                name = "odysee";
                disabled = true;
              }
              {
                name = "peertube";
                disabled = true;
              }
              {
                name = "piped";
                disabled = true;
              }
              {
                name = "rumble";
                disabled = false;
              }
              {
                name = "sepiasearch";
                disabled = true;
              }
              {
                name = "vimeo";
                disabled = true;
              }
              {
                name = "youtube";
                disabled = false;
              }

              {
                name = "brave.news";
                disabled = true;
              }
              {
                name = "google news";
                disabled = true;
              }
            ];
          };
        };

        # The container shares the host network namespace, so bind its nginx to
        # localhost only; the host reverse proxy terminates TLS on :443.
        services.nginx = {
          enable = true;
          virtualHosts."noctua.internal.lan" = {
            listen = [
              {
                addr = "127.0.0.1";
                port = 8080;
                ssl = false;
              }
            ];
            # Override the module's mkDefault alias: serve our themed static files
            locations."/static/".alias = "${searxCustomStatic}/";
          };
        };

        system.stateVersion = "26.05";
      };
    };
  };
}
