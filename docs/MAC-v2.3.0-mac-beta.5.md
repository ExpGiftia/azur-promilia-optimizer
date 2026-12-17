# v2.3.0-mac-beta.5 — Apple Silicon login screen test for the JP client

**The Japanese PC client reached the Yostar login screen on one Apple Silicon Mac.** We want to find out whether other Macs can reproduce that result and where the frame rate drops. Reports from M4 systems with 16 GB or more of unified memory are especially useful.

This is a compatibility test for people who already have the JP client and a working CrossOver setup. It includes test notes and a feedback form. The Windows optimizer is unchanged. No game files, modified runtime, or Mac installer are included.

## What we observed

On December 18, 2026, we launched JP client 1.0.2 through the official Yostar launcher on an A18 Pro Mac with 8 GB of unified memory running macOS 27.0. The test used Rosetta 2, CrossOver 26.3.0 with a local change to Wine's signal handling, and DXMT for Direct3D 11. An earlier run with stock CrossOver stopped at a Rosetta `EmulateForward` error.

The login screen appeared in a 1408 × 881 window. The tester reported a low frame rate, and macOS reported critical memory pressure about two minutes later. We did not record FPS during that run. The cause of the slowdown remains open.

**Testing stopped at the login screen.** Account sign-in, gameplay, sustained performance, and repeatability on M4 remain unverified.

## How to test

1. Start with normal memory pressure in Activity Monitor. Close other demanding workloads and record your current settings.
2. Use the official JP launcher. Time the interval from clicking **Start Game** to the first game window and then to the Yostar login screen. A launcher window alone does not count as a successful game launch.
3. Stop at the login screen without entering account details. If the Mac remains responsive, record memory pressure and swap usage at 30 seconds and 3 minutes. Include FPS only if you can measure it.
4. Quit normally. Repeat up to twice if the first run was stable. Stop early if memory pressure rises sharply, the system becomes unresponsive, or an anti-cheat error appears. Leave all security components enabled.

## Feedback

[Open a prefilled GitHub issue](https://github.com/ExpGiftia/azur-promilia-optimizer/issues/new?title=%5BMac%20beta.5%5D%20JP%20client%20%E2%80%94%20%3Cchip%3E%20%E2%80%94%20%3Cresult%3E&body=%23%23%23%20Mac%20and%20client%0A-%20Mac%20model%2C%20chip%2C%20and%20unified%20memory%3A%0A-%20macOS%20and%20CrossOver%20versions%3A%0A-%20Runtime%20%28stock%20or%20modified%29%2C%20graphics%20backend%2C%20and%20display%20refresh%20rate%3A%0A-%20JP%20launcher%20and%20game%20versions%3A%0A-%20Game%20storage%20%28internal%20SSD%2C%20external%20drive%2C%20or%20network%20share%29%3A%0A%0A%23%23%23%20Launch%20results%0A-%20Furthest%20stage%20%28launcher%20%2F%20game%20window%20%2F%20Yostar%20login%20screen%20%2F%20other%29%3A%0A-%20Login%20screen%20reached%20on%20___%20of%20___%20attempts%3A%0A-%20Time%20from%20Start%20Game%20to%20the%20first%20window%20and%20to%20the%20login%20screen%3A%0A-%20Window%20size%20and%20display%20mode%3A%0A-%20FPS%20and%20measurement%20tool%2C%20if%20available%3A%0A-%20Memory%20pressure%20and%20swap%20used%20at%2030%20seconds%20and%203%20minutes%3A%0A-%20Audio%20stalls%2C%20input%20lag%2C%20or%20black%20screen%3A%0A-%20Did%20the%20game%20and%20launcher%20exit%20cleanly%3F%0A%0A%23%23%23%20If%20something%20failed%0A-%20Steps%20to%20reproduce%3A%0A-%20Exact%20error%20code%20and%20last%20visible%20screen%3A%0A-%20Short%2C%20redacted%20log%20excerpt%20%28optional%29%3A) or copy the form below. Failed launches are useful too. Mark anything you could not measure as `N/A`. Remove email addresses, account IDs, tokens, and personal file paths before submitting. Please leave out full logs and login screenshots.

```markdown
### Mac and client
- Mac model, chip, and unified memory:
- macOS and CrossOver versions:
- Runtime (stock or modified), graphics backend, and display refresh rate:
- JP launcher and game versions:
- Game storage (internal SSD, external drive, or network share):

### Launch results
- Furthest stage (launcher / game window / Yostar login screen / other):
- Login screen reached on ___ of ___ attempts:
- Time from Start Game to the first window and to the login screen:
- Window size and display mode:
- FPS and measurement tool, if available:
- Memory pressure and swap used at 30 seconds and 3 minutes:
- Audio stalls, input lag, or black screen:
- Did the game and launcher exit cleanly?

### If something failed
- Steps to reproduce:
- Exact error code and last visible screen:
- Short, redacted log excerpt (optional):
```
