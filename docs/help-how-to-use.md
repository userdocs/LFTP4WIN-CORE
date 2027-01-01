There is a help folder with some tools to edit scripts,files and fix permissions.

`remove usb.cmd` - Run this before you unplug the drive. It closes the programs that run from this LFTP4WIN folder and removes what the folder left in the registry of Windows. Programs from anywhere else are left alone. It asks first when `lftp` or WinSCP is running, because closing them cuts off a download. An editor with a file that is not saved stays open. The scheduled task of lftpsync is kept.

`remove from this pc.cmd` - Run this before you delete the LFTP4WIN folder. It does the same, and also removes the scheduled task of lftpsync when it is the one of this folder. It does not delete the folder itself.

`start notepad++.cmd` - Will load the included notepad ++ and some important files.

`start - vscode.cmd` - If you have installed VSCode using the [`install_vscode`](functions?id=install_vscode) function it will load VSCode.

> [!warning|iconVisibility:hidden|labelVisibility:hidden|style:callout] Use these troubleshooting files with caution! They are not to be used casually

From version `2.0` these files should no longer be needed but there are still Cygwin issues with moving the from one computer to another for files outside the `$HOME` directory and this file will fix that.

`troubleshooting - ownership.cmd` - Use only if you are have file ownership issues with transferred files or when moving the portable installation between devices.

> [!attention|iconVisibility:hidden|labelVisibility:hidden|style:callout] Use this troubleshooting file with caution! It should not be needed or used casually
