With the release of version `2.0` there is a file called `LFTP4WIN-import.cmd` in the top level of the solution. When you run this file it will ask you to select another LFTP4WIN (2.0 or newer) directory that you want to import your settings from.

It will import these files and settings:

- Home folder - This is your bash home directory when you use `~` or `$HOME`
- Keyfiles
- Downloads
- notifications
- `lftp-conf-override.sh` script file
- `lftpsync-config.sh` script file
- WinSCP settings
- Kitty settings

The main `system/etc/lftp.conf` is not imported. Copy your changes to it yourself.

The import does not change your scheduled task. As long as the new LFTP4WIN folder replaces the old one after the import is complete your scheduled task will continue to work. To move a folder, see [Moving the folder](https://github.com/userdocs/LFTP4WIN#moving-the-folder).

The WinSCP custom commands are loaded as WinSCP extension files and are independent from the main `WinSCP.ini` file. Extensions are loaded from the `system/applications/winscp` directory and have the name format of `winscp-command-name.WinSCPextension` and they are automatically loaded into WinSCP when it starts. You can add your own in the same way.

> [!tip|iconVisibility:hidden|labelVisibility:hidden|style:callout] Extensions can have the extension of the language they use. So `winscp-command-name.WinSCPextension` can be `winscp-command-name.WinSCPextension.sh` if it is a bash script

**ConEmu:** This program automatically checks for updates when running. It will prompt you.

**WinSCP:** This comes with the LFTP4WIN CORE files. An update of these puts the included version back, also when you have replaced it with a newer one.

**Kitty and Pageant:** The same goes for these.

**Cygwin and the LFTP4WIN CORE files:** Use the `LFTP4WIN-updater.cmd` file. It [asks what to update](https://github.com/userdocs/LFTP4WIN#updating).
