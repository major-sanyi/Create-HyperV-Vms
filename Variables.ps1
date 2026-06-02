 #Prerequisites:

 ## Have Hyper-v Enabled and run the script in admin mode
 ## Have a template VHD, where windows is already installed. Recommended to use the IoT version.
 
 # ── Customise these paths/settings ────────────────────────────────────────
 $VHDXTemplatePath = "C:\vhd\TESZT ORIGIN IOT.vhdx"
 $VMStoragePath    = "C:\ProgramData\Microsoft\Windows\Hyper-V"
 $VHDXStoragePath  = "D:\VHDs"
 $SwitchName       = "Default Switch"  # Must already exist
 $MemoryBytes      = 2048MB              # Startup RAM per VM
 $VMCount          = 15
 $VMPrefix         = "VM"
 $GuestCredUser    = "IotAndy"    # Guest OS local admin
 $GuestCredPass    = "P@ssw0rd!"        # ← change or prompt below

 function Get-VMName ([int]$Index) { "{0}-{1:D3}" -f $VMPrefix, $Index }
