# NoShorts

YouTube on the iPhone and iPad, full screen and without Shorts. A small app of
its own: it shares nothing with Tasty Desk except this repository and its
TestFlight keys.

It shows YouTube's own site and runs `App/youtube-no-shorts.user.js` in it. The
same file works on its own in Safari (Userscripts) and Chrome (Tampermonkey).
Only YouTube and Google sign-in open inside; any other link opens in Safari.

## TestFlight

Once: register the bundle ID `com.tastydesk.noshorts` (developer.apple.com ->
Identifiers), create an app with it in App Store Connect, and add yourself to
an internal testing group.

Each build: Actions -> NoShorts app -> Run workflow.
