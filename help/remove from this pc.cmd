@echo off
:: For when LFTP4WIN goes from this PC for good. It does what "remove usb.cmd" does, and removes the scheduled task of lftpsync too.
"%~dp0remove usb.cmd" task
