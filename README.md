<p align="center">
  <img src="docs/media/logo.png" width="160" alt="Dial In logo: a coffee cup with a grinder dial in it">
</p>

<h1 align="center">Dial In</h1>

<p align="center"><b>Your playful coffee companion: from a bag of beans to a cup that tastes right.</b></p>

<p align="center">
  Web app now, Android and iOS soon &nbsp;|&nbsp; Free and open source &nbsp;|&nbsp; No account, no ads, no tracking
</p>

<p align="center">
  <a href="https://ueen.github.io/dial-in/"><b>Open the web app</b></a>
</p>

---

Dialing in coffee shouldn't feel like homework. Dial In walks you from beans to grind to brew, then asks one
question: *how did it taste?* Tap sour, bitter or balanced, and it tells you what to change next time.

<p align="center">
  <img src="docs/media/screen-home.png" width="200" alt="Home: Beans, Grind, Brew and Taste & Fix tiles">
  <img src="docs/media/screen-grind.png" width="200" alt="Grind: a grinder dial with a suggested setting">
  <img src="docs/media/screen-brew.png" width="200" alt="Brew: espresso dose, ratio and yield">
  <img src="docs/media/screen-taste.png" width="200" alt="Taste & Fix: the fix above the taste grid">
</p>

## Features

**☕ Beans**
Snap the label, pick the roast on a colour spectrum, add the roast date. Dial In knows how old your beans are
and starts every brew with sensible defaults for that roast.

**⚙️ Grind**
Set up your grinder once: its numbers, its clicks, which way is finer. Then turn a real-feeling dial with a
click you can feel. Dial In remembers what worked for each bean and suggests where to start.

**⏱️ Brew**
*Espresso:* dose, ratio and yield as big linked spinners, presets for ristretto, lungo and turbo, and a
shot timer.
*Filter:* pick a recipe and follow a full-screen, step-by-step pour guide with a chime and the screen kept on.
Share recipes as a link, QR code or text.

**👅 Taste & Fix**
Tap what you taste on a 3×3 grid: sour to bitter, and thick to watery for espresso (strong to weak for
filter). Get a clear fix: grind finer or coarser by exactly how many clicks, or change the yield. Save it, and
your next brew starts there.

**📒 History**
Every brew and every tasting is kept. Good grinds get a star, and any brew can be loaded again in one tap.

## Your data stays yours

- Works fully offline. There is no account, no server and no analytics.
- Everything is stored on your device. Export a backup file whenever you like and import it on another one.

## Get it

| Platform | Status |
|---|---|
| Web (installable) | [ueen.github.io/dial-in](https://ueen.github.io/dial-in/) |
| Android | Coming soon |
| iOS | Coming soon |

Dial In is in beta. Feedback and bug reports are welcome in
[Issues](https://github.com/ueen/dial-in/issues).

## How it was made

Dial In was built with heavy AI assistance: most of the code was written by Anthropic's Claude, using Claude Code.
It was made under close human supervision. The maintainer set the direction and made every product and design
decision. They reviewed each change and tried it in the app before it went in.

## Credits

- Filter recipes by James Hoffmann, from the library of [Timer.Coffee](https://www.timer.coffee) by Anton
  Karliner (GPL-3.0).
- Freshness bands (when beans are resting, ideal or fading) are based on:
  - Emma Sage, [What is the Shelf Life of Roasted Coffee? A Literature Review on Coffee
    Staling](https://sca.coffee/sca-news/2012/02/15/what-is-the-shelf-life-of-roasted-coffee-a-literature-review-on-coffee-staling-bjcx7),
    Specialty Coffee Association, 2012: when beans go stale.
  - Xiuju Wang, [Understanding the Formation of CO2 and Its Degassing Behaviours in
    Coffee](https://atrium.lib.uoguelph.ca/server/api/core/bitstreams/ee9d7e24-7df2-42b0-a66a-e88dc6f2c70e/content),
    PhD thesis, University of Guelph, 2014: how long beans degas, and how roast level changes it.

  The exact day counts per roast level are our own estimate from these sources.
- Fonts: [Bricolage Grotesque](https://fonts.google.com/specimen/Bricolage+Grotesque) and
  [Inter](https://fonts.google.com/specimen/Inter), SIL Open Font License.

## License

Dial In is free software under the [GNU General Public License v3.0](LICENSE): you can use, study, share and
change it.

Want to build it yourself? See [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md).
