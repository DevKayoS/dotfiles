# Windows PATH enxuto: cada pasta /mnt/c no PATH deixa `type -q`, completion e
# "command not found" lentos (varredura via 9p). Tira todas e devolve só as úteis.
set -l win_keep \
    /mnt/c/Windows/system32 \
    /mnt/c/Windows \
    /mnt/c/Windows/System32/WindowsPowerShell/v1.0 \
    /mnt/c/Users/kayo-silva/AppData/Local/Microsoft/WindowsApps \
    "/mnt/c/Users/kayo-silva/AppData/Local/Programs/Microsoft VS Code/bin" \
    "/mnt/c/Program Files/glzr.io/GlazeWM/cli"

set -l clean
for p in $PATH
    string match -q '/mnt/*' -- $p; or set -a clean $p
end
set -gx PATH $clean $win_keep
