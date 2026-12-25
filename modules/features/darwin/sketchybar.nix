{ inputs, config, ... }:
let
  c = config.theme.colors;
  f = config.theme.fonts;
  hex = color: builtins.replaceStrings [ "#" ] [ "0xff" ] color;
  barBg = builtins.replaceStrings [ "#" ] [ "0x99" ] c.base;
  barBorder = builtins.replaceStrings [ "#" ] [ "0x66" ] c.surface2;
in
{
  flake.modules.darwin.sketchybar =
    { pkgs, ... }:
    let
      workspaceScript = pkgs.writeShellScript "sketchybar-aerospace" ''
        FOCUSED="''${FOCUSED_WORKSPACE:-$(aerospace list-workspaces --focused 2>/dev/null || echo 1)}"
        NON_EMPTY=" $(aerospace list-workspaces --monitor all --empty no 2>/dev/null | tr '\n' ' ') "

        ARGS=()
        for sid in 1 2 3 4 5 6 7 8 9; do
          if [ "$sid" = "$FOCUSED" ]; then
            ARGS+=(
              --set "space.$sid"
              drawing=on
              background.drawing=on
              background.color=${hex c.green}
              label.color=${hex c.crust}
            )
          else
            if [ "$sid" -le 3 ]; then
              DRAW=on
            else
              case "$NON_EMPTY" in
                *" $sid "*) DRAW=on ;;
                *) DRAW=off ;;
              esac
            fi

            ARGS+=(
              --set "space.$sid"
              drawing="$DRAW"
              background.drawing=off
              label.color=${hex c.subtext0}
            )
          fi
        done

        sketchybar "''${ARGS[@]}"
      '';

      frontAppScript = pkgs.writeShellScript "sketchybar-front-app" ''
        if [ "$SENDER" = "front_app_switched" ]; then
          sketchybar --set "$NAME" label="$INFO"
        fi
      '';

      clockScript = pkgs.writeShellScript "sketchybar-clock" ''
        sketchybar --set "$NAME" label="$(date '+%a %d %b  %H:%M')"
      '';

      batteryScript = pkgs.writeShellScript "sketchybar-battery" ''
        PERCENTAGE="$(pmset -g batt | grep -Eo "\d+%" | cut -d% -f1)"
        CHARGING="$(pmset -g batt | grep 'AC Power')"

        if [ -z "$PERCENTAGE" ]; then
          exit 0
        fi

        if [ -n "$CHARGING" ]; then
          ICON="󰂄"
          COLOR="${hex c.green}"
        elif [ "$PERCENTAGE" -le 20 ]; then
          ICON="󰁺"
          COLOR="${hex c.red}"
        elif [ "$PERCENTAGE" -le 50 ]; then
          ICON="󰁾"
          COLOR="${hex c.yellow}"
        else
          ICON="󰁹"
          COLOR="${hex c.green}"
        fi

        sketchybar --set "$NAME" icon="$ICON" icon.color="$COLOR" label="''${PERCENTAGE}%"
      '';

    in
    {
      imports = [ inputs.spoticow.darwinModules.default ];

      fonts.packages = [
        pkgs.nerd-fonts.jetbrains-mono
      ];

      services.sketchybar = {
        enable = true;
        extraPackages = [
          pkgs.aerospace
          pkgs.jq
        ];
        config = ''
          sketchybar --bar \
            height=25 \
            margin=12 \
            y_offset=10 \
            corner_radius=8 \
            border_width=1 \
            border_color=${barBorder} \
            shadow=on \
            blur_radius=1 \
            position=top \
            sticky=on \
            topmost=window \
            padding_left=10 \
            padding_right=10 \
            padding_top=10 \
            padding_bottom=8 \
            color=${barBg}

          sketchybar --default \
            icon.font="${f.mono}:Bold:12.0" \
            icon.color=${hex c.text} \
            icon.padding_left=6 \
            icon.padding_right=4 \
            label.font="${f.mono}:Medium:11.0" \
            label.color=${hex c.text} \
            label.padding_left=4 \
            label.padding_right=6 \
            background.corner_radius=6 \
            background.height=20

          sketchybar --add event aerospace_workspace_change

          FOCUSED="$(aerospace list-workspaces --focused 2>/dev/null || echo 1)"
          NON_EMPTY=" $(aerospace list-workspaces --monitor all --empty no 2>/dev/null | tr '\n' ' ') "

          for sid in 1 2 3 4 5 6 7 8 9; do
            if [ "$sid" = "$FOCUSED" ]; then
              DRAW=on
              BG_DRAW=on
              BG_COLOR=${hex c.green}
              LBL_COLOR=${hex c.crust}
            else
              if [ "$sid" -le 3 ]; then
                DRAW=on
              else
                case "$NON_EMPTY" in
                  *" $sid "*) DRAW=on ;;
                  *) DRAW=off ;;
                esac
              fi
              BG_DRAW=off
              BG_COLOR=${hex c.surface0}
              LBL_COLOR=${hex c.subtext0}
            fi

            sketchybar --add item "space.$sid" left \
              --set "space.$sid" \
                drawing="$DRAW" \
                label="$sid" \
                label.padding_left=8 \
                label.padding_right=8 \
                label.color="$LBL_COLOR" \
                icon.drawing=off \
                background.drawing="$BG_DRAW" \
                background.color="$BG_COLOR" \
                click_script="aerospace workspace $sid"
          done

          sketchybar --add item space_observer left \
            --subscribe space_observer aerospace_workspace_change \
            --set space_observer \
              drawing=off \
              updates=on \
              script="${workspaceScript}"

          sketchybar --add item front_app left \
            --subscribe front_app front_app_switched \
            --set front_app \
              icon="󰣆" \
              icon.color=${hex c.aqua} \
              label.color=${hex c.aqua} \
              padding_left=10 \
              script="${frontAppScript}"

          sketchybar --add item clock center \
            --set clock \
              update_freq=30 \
              script="${clockScript}"

          sketchybar --add item battery right \
            --subscribe battery system_woke power_source_change \
            --set battery \
              update_freq=120 \
              script="${batteryScript}"

          sketchybar --add item spoticow right \
            --set spoticow \
              drawing=off \
              icon="󰎈" \
              icon.color=${hex c.green} \
              label.color=${hex c.text} \
              label.max_chars=80 \
              padding_right=10 \
              click_script="/usr/bin/pkill -USR1 -f '[s]poticow --sketchybar'"

          sketchybar --update
        '';
      };

      services.spoticow = {
        enable = true;
        offset = "-800ms";
      };
    };
}
