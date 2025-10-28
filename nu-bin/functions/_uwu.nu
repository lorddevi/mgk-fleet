# MGK-FLEET UWU OUTPUT MODULE
#
# This module provides a standardized, namespaced output system for all Nushell scripts.
# It is structured as a module named `uwu` to be imported from the `_uwu.nu` file.
#
# --- USAGE ---
#
# 1. Import the module:
#    > use _uwu.nu uwu
#
# 2. Set the verbosity level (optional):
#    > uwu set_verbosity 3 # Enable debug output
#
# 3. Print messages:
#    > uwu out "This is an info message."
#
# 4. Print messages without the [UwU] prefix or styling:
#    > uwu out-np "This is a plain message."

# --- IMPLEMENTATION ---

export module uwu {

    const UWU_VERBOSITY_FILE = "/tmp/.mgk_fleet_uwu_verbosity"

    const _styles = {
        error:   { text: "ERROR/WARNING", emoji: "❌", color: (ansi red), style: (ansi red_bold) },
        info:    { text: "INFO", emoji: "👾", color: (ansi cyan), style: (ansi cyan_bold) },
        debug:   { text: "DEBUG", emoji: "🐛", color: (ansi green), style: (ansi green_bold) },
        unknown: { text: "UNKNOWN LEVEL", emoji: "❓", color: (ansi magenta), style: (ansi magenta_bold) }
    }

    # Sets the global verbosity level for all uwu commands by writing to a temp file.
    export def set_verbosity [level: int] {
        $level | into string | save -f $UWU_VERBOSITY_FILE
    }

    # The main command for styled and verbose output.
    export def out [...params: any] {
        let first_param = $params | first
        let args = if ($first_param | describe) == "int" {
            { level: $first_param, msg_params: ($params | skip 1) }
        } else {
            { level: 2, msg_params: $params }
        }

        let __level = $args.level
        let __message = $args.msg_params | str join " "
        let __verbosity = if ($UWU_VERBOSITY_FILE | path exists) { open $UWU_VERBOSITY_FILE | into int } else { 2 }

        if $__verbosity >= $__level {
            let uwu_prefix = [ (ansi dark_gray), "[", (ansi blue), "U", (ansi cyan), "w", (ansi blue), "U", (ansi dark_gray), "]", (ansi yellow), ":" ] | str join

            let __style = match $__level {
                1 => { $_styles.error }
                2 => { $_styles.info }
                3 => { $_styles.debug }
                _ => { $_styles.unknown }
            }

            let msg_prefix = [ $__style.style, " ", $__style.emoji, " ", $__style.text, ":" ] | str join

            let string_parts = [
                $uwu_prefix,
                " ",
                $msg_prefix,
                " ",
                $__style.color,
                $__message,
                (ansi reset)
            ]
            print ($string_parts | str join)
        }
    }

    # A version of `out` that prints a plain message without any prefix or styling.
    export def "out-np" [...params: any] {
        let first_param = $params | first
        let args = if ($first_param | describe) == "int" {
            { level: $first_param, msg_params: ($params | skip 1) }
        } else {
            { level: 2, msg_params: $params }
        }

        let __level = $args.level
        let __message = $args.msg_params | str join " "
        let __verbosity = if ($UWU_VERBOSITY_FILE | path exists) { open $UWU_VERBOSITY_FILE | into int } else { 2 }

        if $__verbosity >= $__level {
            print $__message
        }
    }
}