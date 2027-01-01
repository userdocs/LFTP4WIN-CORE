There is a help folder with some tools to edit scripts,files and fix permissions.

`remove usb.cmd` - Run this before you unplug the drive. It closes the programs that run from the `system` folder of this LFTP4WIN folder and removes the values that they left in the registry of Windows, and files that hold a password after a command was cut off. Programs from anywhere else are left alone. Save your work and close Notepad++ or VSCode first: the file does nothing while one of them is open. It asks first when `lftp` or WinSCP is running, because closing them cuts off a download or upload. The scheduled task of lftpsync is kept. Start it from the Windows Explorer.

`remove from this pc.cmd` - Run this before you delete the LFTP4WIN folder. It does the same, and also removes the scheduled task of lftpsync when it is the one of this folder. It does not delete the folder itself. Your keys, passwords, downloads and text that you did not save in Notepad++ may be in it.

`start - notepad ++.cmd` - Will load the included notepad ++ and some important files.

`start - vscode.cmd` - If you have installed VSCode using the [`install_vscode`](functions?id=install_vscode) function it will load VSCode.

> [!warning|iconVisibility:hidden|labelVisibility:hidden|style:callout] Use these troubleshooting files with caution! They are not to be used casually

From version `2.0` these files should no longer be needed but there are still Cygwin issues with moving the from one computer to another for files outside the `$HOME` directory and this file will fix that.

`troubleshooting - ownership.cmd` - Use only if you are have file ownership issues with transferred files or when moving the portable installation between devices. It makes you the owner of the files and resets their permissions. If it says that not every permission could be reset, right-click it and choose "Run as administrator".
