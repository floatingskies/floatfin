# fish completion for soda(1) — installed in vendor_completions.d, so it is
# picked up automatically by every fish session.

set -l soda_commands status verify rebase rollback update checkup gui gaming latency sky shell integration fuse budgie fetch help version

# Wallpaper names offered by `soda sky wallpaper`.
function __soda_wallpapers
    for f in (path filter -f /usr/share/backgrounds/floatfin/*)
        string replace -r '\.[^.]*$' '' -- (path basename $f)
    end
end

complete -c soda -f
complete -c soda -n "not __fish_seen_subcommand_from $soda_commands" \
    -a "status" -d "Status summary (image, updates, failed units)"
complete -c soda -n "not __fish_seen_subcommand_from $soda_commands" \
    -a "verify" -d "Cosign verification with the installed key"
complete -c soda -n "not __fish_seen_subcommand_from $soda_commands" \
    -a "rebase" -d "Switch to another image, signature enforced"
complete -c soda -n "not __fish_seen_subcommand_from $soda_commands" \
    -a "rollback" -d "Boot the previous deployment"
complete -c soda -n "not __fish_seen_subcommand_from $soda_commands" \
    -a "update" -d "Download and stage the next image, then offer a reboot"
complete -c soda -n "not __fish_seen_subcommand_from $soda_commands" \
    -a "checkup" -d "Degradation report vs the stock image"
complete -c soda -n "not __fish_seen_subcommand_from $soda_commands" \
    -a "gui" -d "The Soda panel: wallpapers, updates, the fox"
complete -c soda -n "not __fish_seen_subcommand_from $soda_commands" \
    -a "gaming" -d "Launch options and installed gaming tools"
complete -c soda -n "not __fish_seen_subcommand_from $soda_commands" \
    -a "latency" -d "Latency/frametime/boot-time harness"
complete -c soda -n "not __fish_seen_subcommand_from $soda_commands" \
    -a "sky" -d "Sky Shell presets, wallpapers, accent, focus"
complete -c soda -n "not __fish_seen_subcommand_from $soda_commands" \
    -a "shell" -d "Default shell and alias layer"
complete -c soda -n "not __fish_seen_subcommand_from $soda_commands" \
    -a "integration" -d "GTK, Qt, portals and FUSE status"
complete -c soda -n "not __fish_seen_subcommand_from $soda_commands" \
    -a "fuse" -d "Mount and unmount FUSE filesystems"
complete -c soda -n "not __fish_seen_subcommand_from $soda_commands" \
    -a "budgie" -d "Budgie theme, icons and session status"
complete -c soda -n "not __fish_seen_subcommand_from $soda_commands" \
    -a "fetch" -d "Show the fox fastfetch banner"
complete -c soda -n "not __fish_seen_subcommand_from $soda_commands" \
    -a "help" -d "Show the command list"
complete -c soda -n "not __fish_seen_subcommand_from $soda_commands" \
    -a "version" -d "Print the edition and CLI version"

# --- sky ------------------------------------------------------------------
complete -c soda -n "__fish_seen_subcommand_from sky; and not __fish_seen_subcommand_from status list set wallpaper accent dark light random focus reset help" \
    -a "status list set wallpaper accent dark light random focus reset help"
complete -c soda -n "__fish_seen_subcommand_from sky; and __fish_seen_subcommand_from set preset" \
    -a "floating outset tree adventure firewatch anime" -d "preset"
complete -c soda -n "__fish_seen_subcommand_from sky; and __fish_seen_subcommand_from accent color colour" \
    -a "blue teal green yellow orange red pink purple slate"
complete -c soda -n "__fish_seen_subcommand_from sky; and __fish_seen_subcommand_from focus quiet" \
    -a "on off toggle"
complete -c soda -n "__fish_seen_subcommand_from sky; and __fish_seen_subcommand_from wallpaper wall" \
    -a "(__soda_wallpapers)"

# --- shell ----------------------------------------------------------------
complete -c soda -n "__fish_seen_subcommand_from shell; and not __fish_seen_subcommand_from status set list aliases" \
    -a "status set list aliases"
complete -c soda -n "__fish_seen_subcommand_from shell; and __fish_seen_subcommand_from set" \
    -a "bash zsh fish"
complete -c soda -n "__fish_seen_subcommand_from shell; and __fish_seen_subcommand_from aliases" \
    -a "on off"

# --- integration ----------------------------------------------------------
complete -c soda -n "__fish_seen_subcommand_from integration; and not __fish_seen_subcommand_from status qt portals fuse" \
    -a "status qt portals fuse"

# --- fuse -----------------------------------------------------------------
complete -c soda -n "__fish_seen_subcommand_from fuse; and not __fish_seen_subcommand_from status mount unmount" \
    -a "status mount unmount"
complete -c soda -n "__fish_seen_subcommand_from fuse; and __fish_seen_subcommand_from unmount" \
    -a "(__fish_complete_directories)"

# --- budgie ---------------------------------------------------------------
complete -c soda -n "__fish_seen_subcommand_from budgie; and not __fish_seen_subcommand_from status dark light theme icons" \
    -a "status dark light theme icons"
complete -c soda -n "__fish_seen_subcommand_from budgie; and __fish_seen_subcommand_from icons" \
    -a "papirus papirus-dark papirus-light adwaita"

# --- rebase ---------------------------------------------------------------
complete -c soda -n "__fish_seen_subcommand_from rebase" \
    -a "gts stable latest budgie silverblue silverblue-gts" -d "image tag"
