# Stadia Controller reset and pairing guide

**To factory reset, turn the controller on and hold Assistant + Capture for 6 seconds.** If you just want to switch devices, try [Bluetooth pairing](#bluetooth-pairing) first. It saves you from having to pair your other devices again.

| What you want to do | Buttons | Hold time |
| --- | --- | --- |
| [Clear saved pairings](#factory-reset) | Assistant + Capture, controller on | 6 seconds |
| [Pair a device](#bluetooth-pairing) | Stadia + Y together | 2 seconds |
| [Restart](#restart) | Stadia | 4 seconds to turn off |
| [Force power off](#restart) | Stadia | 8 seconds |
| [Recover a controller that won't respond](#recovery) | Start off, hold Y first, then hold Stadia too | 10 seconds |

The mint rings in the drawings mark the buttons to press. All five actions work directly on the controller. No app, terminal command or Stadia account is needed.

## Factory reset

![Front view with the two round buttons above the Stadia logo highlighted. Assistant is on the left and Capture on the right. Hold both for six seconds while powered on.](images/reset.svg)

1. Disconnect USB. Hold the center Stadia logo button until you feel a vibration or see the light come on.
2. Find the **two small round buttons** directly above the logo. Assistant has four dots on the left. Capture has a square on the right. Skip the two narrow buttons farther up.
3. Press both round buttons together. Keep holding for **6 seconds**.
4. Release when the controller vibrates and the light blinks.
5. On each device you want to reconnect, remove the old Stadia entry from Bluetooth settings and [pair again](#bluetooth-pairing).

**What changes?** The controller forgets its Bluetooth pairings. Your computer or phone may still remember the old connection. Resetting preserves the installed firmware. It won't enable Bluetooth on an original Wi-Fi controller or undo a Bluetooth conversion.

## Bluetooth pairing

![Hold the center Stadia logo and Y, the top button in the right-hand diamond, together for two seconds.](images/pair.svg)

1. Unplug USB. If a previously paired device is nearby, temporarily switch off Bluetooth on that device to prevent automatic reconnection.
2. Turn the controller on. If the light already pulses orange, skip to step 4.
3. Hold **Stadia + Y together for 2 seconds**. Release when the light pulses orange. Y is the top button in the group on the right.
4. Open the Bluetooth device list on the device you want to use. Choose the entry containing **Stadia** and approve any pairing prompt.
5. Look for a steady white light. [Test the inputs](#test-the-inputs) before launching a game.

| Device | Where to pair |
| --- | --- |
| Windows 11 | Settings > Bluetooth & devices > Add device > Bluetooth |
| Windows 10 | Settings > Devices > Bluetooth & other devices > Add Bluetooth or other device > Bluetooth |
| Android | Settings > Connected devices > Pair new device |
| Samsung Galaxy | Settings > Connections > Bluetooth > Available devices |
| macOS | System Settings > Bluetooth > Nearby Devices > Connect |
| Linux | Desktop Bluetooth settings or [bluetoothctl](#linux-terminal-pairing) |

Menu names vary by version. For a stale entry, use **Remove device**, **Forget** or **Unpair** first.

### Reading the light during wireless setup

| Light | Meaning | Next step |
| --- | --- | --- |
| Pulsing orange | Available for pairing in Bluetooth mode | Select it in the device list |
| Blinking white | Trying to reconnect | Wait briefly or enter pairing mode to switch devices |
| Solid white | Connected | Check that the game receives input |

These cues assume Bluetooth firmware and a disconnected USB cable. An orange light alone doesn't establish which firmware you have.

## Restart

![The center Stadia logo button is highlighted. Hold for four seconds to shut down normally or eight seconds to force power off.](images/power.svg)

1. Disconnect any USB cable. For normal wireless shutdown, hold **Stadia for 4 seconds** until the light goes out.
2. If the controller is frozen, hold **Stadia for 8 seconds** to force it off.
3. Release, then hold Stadia again until it vibrates. For wired play, reconnect the cable instead.

A restart keeps your pairings. If the same device still won't reconnect, forget its saved controller entry and try pairing again.

## Recovery

![Start with the controller off. Hold Y first, then press the center Stadia button while keeping Y held for ten seconds.](images/recover.svg)

1. Charge for **30 minutes** with a known-working USB-C cable and charger.
2. Disconnect the cable and start with the controller off.
3. Press and keep holding **Y**. Now press **Stadia** and hold both for **10 seconds**. Release both.
4. Hold Stadia for **2 seconds** or reconnect power.
5. If there's still no response, try another cable and USB port. If you can power it on but pairing still fails, try the [factory reset](#factory-reset).

**Timing matters.** The short simultaneous press starts pairing. The longer sequence starting with Y is Google's recovery procedure for an unresponsive controller.

## Test the inputs

To isolate a Bluetooth issue, connect directly to a computer using a **USB-C data cable**. A charge-only cable can light up the controller without passing input. Test once wired, then unplug and repeat over Bluetooth.

### Windows

1. Press **Win + R**, enter the following command and press Enter.

   ```text
   joy.cpl
   ```

2. Select the Stadia controller, choose **Properties**, then open **Test**.
3. Move both sticks, press the D-pad and face buttons, and squeeze the triggers. Watch for moving axes and button indicators.
4. If input works here but the game ignores it, check the game's controller settings. For a Steam game, try **Library > right-click the game > Properties > Controller > Enable Steam Input** and relaunch.

Optional PowerShell checks for a currently detected device with Stadia in its name.

```powershell
Get-PnpDevice -PresentOnly | Where-Object { $_.FriendlyName -like '*Stadia*' } |
    Format-Table Status, Class, FriendlyName
```

An empty result can also mean Windows used a generic device name. Check the game controller panel before drawing conclusions.

### Linux terminal pairing

Use this if your distribution has BlueZ and you prefer the terminal. Skip it if you already paired through Settings.

1. Open a terminal and run `bluetoothctl`.
2. At its prompt, enter these commands one at a time.

   ```text
   power on
   agent on
   default-agent
   scan on
   ```

3. Hold Stadia + Y for 2 seconds. Find the line containing Stadia and copy its Bluetooth address.
4. Replace **XX:XX:XX:XX:XX:XX** below with that address. Run each line separately, waiting for pairing to finish. Approve the prompt for your controller if asked. If it already connected, skip the connect line.

   ```text
   pair XX:XX:XX:XX:XX:XX
   trust XX:XX:XX:XX:XX:XX
   connect XX:XX:XX:XX:XX:XX
   info XX:XX:XX:XX:XX:XX
   scan off
   quit
   ```

5. Look for `Connected: yes` in the info output. To check inputs, run `evtest` if installed, choose the Stadia gamepad from the list, press buttons and look for events. Press **Ctrl + C** to exit. If access is denied, use your desktop's controller tester or Steam's input test.

## What's the catch?

- **Wireless requires the Bluetooth firmware.** Google's [former updater](https://stadia.google.com/controller/) redirects to its shutdown page as of December 2026. If the controller was never converted, use USB. A reset doesn't install firmware. An existing Bluetooth conversion is permanent.
- **The host needs Bluetooth Low Energy (BLE).** If the controller appears on a phone but never on the PC, check the PC's Bluetooth adapter and driver.
- **The headset jack doesn't carry audio over Bluetooth.** Plug headphones into the phone or computer instead. Vibration support varies by platform.
- **Connected doesn't guarantee game support.** Some games expect an Xbox-style XInput controller. If the operating system sees button presses, check game mapping before resetting again.

## Official references

- [Google's reset and recovery instructions](https://support.google.com/stadia/answer/9584135?hl=en)
- [Google's button layout and power controls](https://support.google.com/stadia/answer/9565956?hl=en)
- [Google's Bluetooth, USB and compatibility notes](https://support.google.com/stadia/answer/13067284?hl=en) - the historical updater instructions are outdated.

Independent community guide. The original SVG drawings are simplified front views. No firmware or drivers are included.
