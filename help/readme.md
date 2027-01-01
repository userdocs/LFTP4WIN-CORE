# Help files - how to use.

`remove usb.cmd` - Run this before you unplug the drive. It closes the programs that run from this LFTP4WIN folder and removes what the folder left in the registry of Windows. Programs from anywhere else are left alone. It asks first when `lftp` or WinSCP is running, because closing them cuts off a download. An editor with a file that is not saved stays open. The scheduled task of lftpsync is kept.

`remove from this pc.cmd` - Run this before you delete the LFTP4WIN folder. It does the same, and also removes the scheduled task of lftpsync when it is the one of this folder. It does not delete the folder itself.

`start notepad++.cmd` - Will load the included notepad ++ and some important files.

*Use these troubleshooting files with caution! They are not to be used casually.*

From version `2.0` these files should no longer be needed but I'll leave them here just in case.

`troubleshooting - ownership.cmd` - Use only if you are have file ownership issues with transferred files.