Here is a brief description of scripts included.

> [!tip|iconVisibility:hidden|labelVisibility:hidden|style:callout] The `lftpsync.sh` script and the `mirror-to-local` and `pget-to-local` commands use the same hard coded lock file `lftp-winscp.lock` so as not to run another download in parallel while any other download are in progress. They will all check to see if lftp is actually running and clear dead lock files.

`functions.sh` - The heart of the solution. It contains functions used across most scripts to process information passed by WinSCP.

`lftpsync.sh` - A mirror script for use with ConEmu or as a scheduled task. The original idea of this project.

`lftpsync-config.sh` - The settings file for the `lftpsync.sh` script.

`lftp-conf-override.sh` - A script accessed by the custom command `lftp-conf-override` to change or reset the main variables used for the `mirror-to-local` and `pget-to-local` commands.

`lftpsync.cmd` - This is file the the Windows Task Scheduler uses to process the `lftpsync.sh` task.
