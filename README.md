<p align="center">
  <img src="docs/images/garland.png" width="100%" alt="Christmas Lights app icon beneath a string of lights with a switch on the right">
</p>

<h1 align="center">Christmas Lights</h1>

<p align="center">
  A string of lights that hangs below your Mac’s menu bar and dips toward your cursor.
</p>
<p align="center">
  macOS 14+ &nbsp;·&nbsp; Swift &nbsp;·&nbsp; AppKit &nbsp;·&nbsp; <a href="#build-and-run">Build and run</a>
</p>

<p align="center">
  <img src="docs/images/hover.png" width="49%" alt="The wire dips and a purple bulb grows larger under the cursor">
  <img src="docs/images/shatter.png" width="49%" alt="Glass shards fly from the same bulb on the third pass">
</p>

**Catch a color.** Hover over a bulb to make it blink and change colors. Move the cursor away to keep the color you like.

**Break a bulb.** Pass your cursor over the same bulb three times in two seconds to shatter it. Five seconds later, it puts itself back together and lights up again.

## Light modes

Click the switch below the rightmost bulb to cycle through modes on all displays. The lights let clicks pass through, so you can still use the buttons and tabs underneath.

<p align="center">
  <picture>
    <source media="(prefers-reduced-motion: reduce)" srcset="docs/images/chase.png">
    <img src="docs/images/modes.webp" width="100%" alt="The switch on the right cycles through Chase, Pulse, Steady, and Twinkle">
  </picture>
</p>

| Mode | What you’ll see |
| --- | --- |
| **Twinkle** | Each bulb flickers gently at its own pace. |
| **Chase** | A wave of light travels from left to right. |
| **Pulse** | The bulbs fade out and back in together. The colored glass still catches the light. |
| **Steady** | The lights stay on. Bulbs change color only when you hover over them. |

In the first three modes, one random bulb changes color every five seconds. With **Reduce Motion** enabled in macOS, the lights stay at a constant brightness.

## Build and run

You’ll need a version of Xcode that supports the `.icon` format. Run these commands in Terminal.

```sh
git clone https://github.com/alexzavalny/ChristmasLights.git
cd ChristmasLights
./build.sh
open "Christmas Lights.app"
```

The lights appear below the menu bar on every display. Click the Christmas Lights icon in the menu bar to choose **Hide Lights**, **Show Lights**, or **Quit Christmas Lights**.
