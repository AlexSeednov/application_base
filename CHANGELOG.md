## 0.5.8

* **`SliverAlignedRows`** builds variable-height grid rows lazily and adapts
  the number of columns to the space available to the sliver. Scrolling
  keeps mounted rows without rebuilding them.

## 0.5.7

* **Inline keyboard focus uses a rounded outline on each line.** `InlineText`
  keeps the label's colors, and the outline spans words and spaces even when
  the label wraps.

## 0.5.6

* **Links and actions in a paragraph have one Tab stop.** `InlineText` keeps
  word and URL wrapping, highlights the full label on keyboard focus and
  exposes one accessible name. Web links retain the browser's pointer actions.
* **`BrowserActivity`** exposes document visibility, focus and a subscribable
  stream of changes. Hot restart replaces the previous DOM listener.
* **`RouteLeaveListener`** reports when a mounted `auto_route` page leaves the
  active route hierarchy.
* **`SlottedScrollView` and `SliverFooter`** give scrollable pages full-width
  header and footer slots and align short pages' footers to the viewport.
* **`PullToRefresh`** handles the drag, indicator placement and scroll motion.
  The application supplies indicator content and optional arming feedback.
* **`LayoutClassScope` and `LayoutSwitcher`** share and select adaptive layouts
  using the application's window classification.
* **`WebTextFocusRestorer`** restores input to an eligible field when the
  browser document regains focus.

## 0.5.5

* **Browser marker listeners are replaced after a web hot restart.** DOM
  callbacks from the previous Dart runtime used to survive the restart and
  call stale session objects on `storage` or `visibilitychange`. The bridge
  now stores JavaScript listener handles on the page and removes the previous
  runtime's listeners before the first new subscription. Multiple watchers
  within the current runtime continue to work independently.

## 0.5.4

* **`RouteLink` keeps delayed Ctrl/Cmd+clicks in a separate tab.** When
  accessibility semantics delays the tap until after the DOM click was
  cancelled, the link plugin used to push an internal route into the current
  tab. In-app paths now reach the plugin as full browser URLs, including the
  URL strategy and base path, so its delayed fallback opens a separate tab.
  Plain clicks and nested button actions keep their existing behavior.
  Pinned by `test/route_link_web_test.dart`.

## 0.5.3

* **A box the stored key cannot read no longer stops the launch.** When the
  key that wrote a box is gone — the keychain or the Keystore lost it, a
  backup was restored without it, an iOS app moved to another team — a new
  key is generated and `Hive.openBox` throws `HiveError` for the old box.
  Uncaught, that error stopped the launch every time: the application never
  started again until it was reinstalled. `StorageService.open` now renames
  the files of such a box to `<box>.hive.unreadable-<milliseconds>` and opens
  an empty one in its place; the step is logged as an error, and the data is
  still on the disk should the old key come back. Only Hive's "could not read
  the box" verdict is treated so: any other failure propagates, an adapter
  missing from the build among them. On the web the error propagates as
  before. Pinned by `test/storage_service_test.dart`.

* **hive_ce 2.20.2 or later is required.** Below 2.20.1 Hive's crash
  recovery truncated a box opened with the wrong cipher to nothing, silently;
  2.20.1 throws instead, and that is what `StorageService` now relies on.
  `path_provider`, already in the tree through `hive_ce_flutter`, is a direct
  dependency now.

* README: the *Local storage service* section describes the step and names
  the current Hive versions; the installation example names the current
  version.

## 0.5.2

* **A lost connection is confirmed before the offline mode turns on.** One
  failed request or one "no link" from the interface used to switch the
  application offline at once, and it stayed there until the next ping — up
  to a whole `pingPeriod`. Back from the background such a failure is
  routine: Android keeps the network blocked for the application for a
  moment, and the first request may go into a keep-alive connection the
  server closed long ago. `NetworkServiceBase` now waits
  `lossConfirmationDelay` (1 s by default, override the getter) and pings the
  backend; only a failed ping turns the offline mode on. Losses reported
  meanwhile wait for the same ping, and a request that gets through dismisses
  them. A real loss reaches the offline mode later by the delay plus the
  ping. Pinned by `test/network_service_base_test.dart`.

* **`NetworkOffline`, the confirmed loss.** A new `NetworkEvent`, sent once
  per offline period when the offline mode turns on — the counterpart of
  `NetworkRestore`. `NetworkConnectionLost` is now a report rather than a
  verdict: whatever stops on a loss — a poll, a timer — should stop on
  `NetworkOffline`, or an unconfirmed loss leaves it stopped, since no
  `NetworkRestore` follows. An exhaustive `switch` over `NetworkEvent` needs
  the new case.

* **`ConnectivityService` reads the links again before it reports none.** On
  Android `connectivity_plus` asks `getActiveNetwork()`, which answers "none"
  for a network that is only blocked for the application, in Doze or App
  Standby, until the block is lifted on the return to the foreground. The
  reading on resume used to report that at once. It now gets the same 3 s
  re-check as a stream update, and the re-check reads the links afresh
  instead of trusting the last reading: the plugin does not report a lifted
  block, and a stale "none" delivered from the background stood after the
  network was back. Pinned by `test/connectivity_service_test.dart`.

* **A GET that hit a broken connection is sent once more.** No socket, a
  failed handshake or a `ClientException` (the way `package:http` reports a
  connection closed before the response) gets a second attempt after
  `retryDelay` (0.5 s, override the getter) on a fresh connection, in
  `sendBase` and `catchRedirect` alike. Only a second failure is reported.
  Other methods are never repeated — one that did reach the server would
  apply twice — and neither is a timeout. Pinned by
  `test/request_service_base_test.dart`.

## 0.5.1

* **`EmptyButton` draws its focus ring for itself only.** It used to take
  the focus of anything inside it as its own, so a text field in the child,
  focused while the user typed, got the ring around it as soon as a hardware
  key switched the highlight mode to keyboard — a stray border on an Android
  emulator, or with any IME that sends key events. The ring now follows the
  primary focus of the button's own node. Pinned by
  `test/empty_button_test.dart`.

* README: the installation example names the current version.

## 0.5.0

Breaking: `ApplicationLocale.resolve` and `pushNamed` are removed.

* **`ApplicationLocale` is a widget now, and a language chosen in the
  application holds against the system.** It used to be a
  `localeListResolutionCallback`, and Flutter calls that callback for the
  system languages and for `MaterialApp.locale` alike — the callback could
  not tell one from the other. An application that sets its language from
  its own settings got the chosen language on every rebuild, but a change of
  the system languages in between handed `intl` the system's: when the
  system's choice stayed the same nothing rebuilt, and the interface went on
  in one language while dates and numbers came out in another until the next
  rebuild. Dropping `MaterialApp.locale` to follow the system again was not
  seen at all: Flutter calls no callback for it.

  The widget reads the locale the interface is actually drawn in from
  `Localizations`, whatever chose it, and switches together with the text,
  once the new translations have loaded and before the widgets below
  rebuild. To move: drop `localeListResolutionCallback:
  ApplicationLocale.resolve` and wrap the application in `MaterialApp.builder`
  — `builder: (context, child) => ApplicationLocale(child: child!)`, or
  around the application's own builder chain. Pinned by
  `test/application_locale_test.dart`, the case above included; with the old
  callback that case reproduces.

* **`pushNamed` is removed**, deprecated since 0.4.3 in favour of
  `pushPath(path:)`: it has always taken a path, never a route name.

* README: the *Application locale* section describes the widget, in both
  languages; the installation example names the current version.

## 0.4.9

* **`RequestServiceBase`** logs the cause of a failed connection. For a failed
  TLS handshake the log used to carry only the generic "Handshake error in
  client", and for a socket error only its message; both now include the
  operating system's error — a rejected certificate, a connection reset, an
  unreachable network — so one log line tells them apart.

* **`RequestType.logging`** turns off the routine log lines of a request — its
  sending and a successful response. It is meant for a request repeated on a
  timer, such as a poll, whose every tick would otherwise add two lines to the
  log. On by default, so existing requests log as before. A failure — an
  unexpected status, a timeout, no connection — is logged either way.

## 0.4.8

* **`SheetOverdrag`** (`presentation/view/sheet_overdrag.dart`) and
  **`ModalSheetOverdrag`** (`presentation/view/modal_sheet_overdrag.dart`)
  let a scrollable sheet be dragged by its content. Once the list is at its
  top, a swipe down moves the sheet and closes it instead of overscrolling
  the list; a scrolled list first reaches its top within the same swipe, and
  a swipe back up returns the sheet before it scrolls the list. A modal sheet
  moves through its own route transition (`SheetOverdragTransition`), so the
  barrier fades and the sheet closes by the same thresholds as after a drag
  by its header. A sheet of another kind, such as a full-screen player
  dragged down to minimize, implements `SheetOverdragTarget`.

  A list with no physics of its own gets the interception from a
  `ScrollConfiguration`. A list that sets its physics wraps them with
  `SheetOverdrag.physicsOf`: its physics come first, and
  `BouncingScrollPhysics` never hands the offset on. The two links of such a
  list take the sheet's share once. Tested with iOS and Android physics.

* **`ModalSheetOverdrag.show`** is `showModalBottomSheet` with such a sheet:
  it creates the transition and wraps the content, so the application no
  longer wires the two by hand. It takes the parameters of
  `showModalBottomSheet` except the drag handle: the sheet would be taller
  than its content by the handle, and a drag by the content would outrun the
  finger.

* **`ResponseEntityParsing`** on `ResponseEntity?`
  (`data/remote/entity/response_entity.dart`) is the check a repository makes
  before it reads a response. `parsedOrNull(parse)` parses the body of a
  success and returns `null` otherwise, without parsing; `isOkOrFalse` tells
  whether a response exists and is a success.

* **`NetworkServiceBase.listen`** subscribes to the switches between online
  and offline, one call per switch. It suits an owner that keeps
  subscriptions to cancel rather than listeners on `isOnlineNotifier`.

## 0.4.7

* **`BrowserTab`** (`core/utility/browser_tab.dart`) covers the tab a web
  build runs in. `reload` reloads the page, as the browser button does.
  `readMarker` / `writeMarker` / `watchMarker` share a short string between
  the tabs of the site through `localStorage`: the browser announces a change
  there to the other tabs, unlike IndexedDB, where Hive keeps its boxes. The
  watch callback also fires when the tab becomes visible again, since a tab
  frozen in the background may miss the event. When the browser forbids the
  site to store data, there is no marker and the error is logged. Outside the
  web there is no tab: `isAvailable` is `false`, a marker reads as `null`, and
  the rest does nothing.

  A typical use is keeping a session in step across tabs: a sign-out in one
  tab signs the others out, a sign-in reloads them. The web branch is tested
  in Chrome, with the other tab's `storage` events dispatched by hand.

* **`isHandheld`** (`core/service/platform_service.dart`) — a phone or a
  tablet, as an application or in a browser. A question about the device,
  not the window: a tablet in landscape may get a desktop layout. Safari on
  iPadOS reports itself as macOS, so there it leans on `isTouchInput`. It
  fits decisions a layout cannot make, such as whether a photo picker offers
  the camera, the gallery and files separately or goes straight to the file
  dialog.

## 0.4.6

* **`ContextMenuRegion`** (`presentation/view/context_menu_region.dart`) and
  **`BrowserContextMenuService`**
  (`presentation/service/browser_context_menu_service.dart`) give the right
  mouse button to the application in chosen places only. A right click
  inside the region opens the application's menu, and on the web the browser
  menu is suppressed only while the cursor is over the region; text fields,
  text selection and links elsewhere keep it. The engine has one flag for the
  whole application, so the service counts its owners (the region under the
  cursor and an open menu), and only the last one gives the browser menu
  back; an unbalanced release is logged.
  `BrowserContextMenuService.hold` keeps the suppression for the lifetime of
  a menu shown over a barrier, which takes the cursor out of the region. The
  region releases on dispose as well: the framework sends no `onExit` for a
  widget that vanished from under the cursor. Outside the web the region
  only adds the right-button call of the menu.

  The package test covers the non-web branch only.

## 0.4.5

* **`HeifConverter`** (`presentation/utility/heif_converter.dart`) turns a
  HEIC / HEIF photo into a JPEG right after it is picked, so the preview and
  the upload get the same JPEG. HEIC is the default camera format on iPhone.
  Browsers other than Safari cannot draw it, and many backends accept JPEG
  and PNG only. A file that is not HEIF comes back untouched, and a photo
  that cannot be converted answers `null` with the reason logged. The format
  is told by the first bytes, not by the name. The longest side is capped at
  4096 px, the largest frame a canvas of iOS Safari holds.

  Android, iOS and macOS decode with the system codecs through the engine,
  and the JPEG is encoded on a background isolate: `dart:ui` encodes PNG
  only. The web tries the browser's own decoder first (Safari, and so every
  browser on iOS) and falls back to heic-to 1.5.2 (libheif 1.22.2,
  LGPL-3.0), loaded from the package assets on the first photo that needs
  it. Its CSP build runs without `unsafe-eval` and `wasm-unsafe-eval`, and a
  page under a policy has to allow `blob:` in `worker-src`. The three
  megabytes are declared for the web only and stay out of mobile and desktop
  bundles.

  Brings `image` in as a dependency, for the JPEG encoder outside the web.
  The bound is `^4.5.4`: every application on this stack already has it
  through flutter_launcher_icons, and some pin an older 4.x.

  Verified on the macOS host (`test/heif_converter_test.dart`: size, colours
  and their sides, the bound) and in Chrome through a release build under a
  policy without `unsafe-eval`: frames from 64 × 48 to 4032 × 3024, including
  odd sizes, convert through heic-to. A 12-megapixel photo takes about 0.5 s
  on a desktop, 0.7 s with the first load of the library. heic-to rejects
  frames narrower than 64 px. Safari's own decoder, Android and iOS devices
  are not checked yet.

## 0.4.4

* **`UrlLauncher.downloadLink`** — downloads the file behind a link instead of
  opening it. On the web the link is clicked as an anchor with the `download`
  attribute, so a file of the page's own origin is saved without leaving the
  page. Browsers ignore the attribute for other origins and open such a link;
  the anchor targets a new tab, so the page with the application stays in
  place either way. Outside the web, and on the web if the anchor fails, the
  link goes to `launchLink`.

## 0.4.3

* **`ApplicationLocale`** (`presentation/utility/application_locale.dart`) —
  the locale callback for `MaterialApp.localeListResolutionCallback`. It
  resolves the locale by Flutter's own algorithm and makes it
  the default locale of `intl`, so `DateFormat` and `NumberFormat` format in
  the language of the interface rather than the device's. Left to themselves
  they take the device locale: a Russian-only application on an English phone
  showed English months and decimal points beside Russian text, and the patch
  was a locale pinned into every formatter call — to be undone for each
  language added. The callback runs on start-up and on every change of the
  system languages, and logs the locale it settles on.

  Brings `intl` in as a dependency, as a range: `flutter_localizations` pins
  it to the version its SDK ships, and an exact version here would fight that
  pin on every Flutter upgrade.

* **README in Russian** — `README.ru.md`, a full translation of `README.md`,
  with a language switcher at the top of both. The English file stays the
  source of truth, and every README change is made in both files at once.

* **README checked against the code and brought up to date.** The
  *NavigationServicePro* section told an application to bind
  `NavigationServiceRouter` and `UrlLauncherRouter` in its own DI, while the
  package module has registered both all along — following it registered them
  twice. The doc comments of both contracts said the same and are corrected
  too. The rest: the navigation helpers listed as they are (no
  `openDefaultScreen`, `Future<void>` returns, `popTopScreen`, `navigatePath`,
  `currentRouteName`), `UrlLauncher.sendEmail` under its real name, the Flavor
  setter example importing the file that declares the setter, the GetIt
  example registering through an annotation instead of by hand, the current
  Flutter / Dart / iOS / macOS minimums and package version, the hive versions
  of the storage example with the `analyzer` override they need, `Web` in the
  features list, `ExpansionTilePro` among the widgets, and the typos.

* **README: *API interaction* and *Online / offline state change checker*
  written.** Both sections had been "TBD" since the package began. They now
  cover the request service an application extends, the request types and
  what each field of a request decides, which network event every outcome of
  `sendBase` reports and why a `null` needs no error of its own at the call
  site, the per-call widenings, `SafeService`, and how the offline mode turns
  on and off — the ping, its period, the interface re-check on resume — with
  `ConnectionRestoreMixin` for reloading a screen once the connection is back.

* **README edited for readability, in both languages.** The sections from
  *API interaction* on — the request service, online / offline, haptics, the
  store listing, the locale and the whole *Web* section — read as one dense
  essay each, and the Russian translation made them heavier still. They are
  restructured: one thought per sentence, the wiring first and the reasoning
  after it as a separate paragraph or list, the mechanics of `ScrollActionPro`
  and of the middle-button hold reduced to a pointer at the doc comments that
  already describe them. The calques the Russian text had picked up in
  translation are replaced with plain Russian. The headings *Online / offline
  state change checker* and *Application lifecycle state change checker* are
  now *Online and offline* and *Application lifecycle*, the features list
  matches the headings, `UnfocusingTap`, `OpacityPro` and `EnabledPro` got the
  one-line description they lacked, and `MacOS` is spelled `macOS`.

* **Uploads run with the long timeout.** `RequestPostFormData` and
  `RequestPostFile` take `durationType` like every other request and default
  it to `long`. `longTimeout` has always been documented as the one for heavy
  requests such as a photo upload, yet the upload types could not select it:
  they always ran with the normal 20 seconds, which a large photo on a slow
  mobile link does not fit. The only change for existing callers is that a slow
  upload waits 30 seconds instead of 20 before the offline mode takes over;
  a caller that wants the old limit passes `RequestDurationType.normal`.

* **Every comment in the package reviewed** — `lib/`, `bin/`, `test/`,
  `pubspec.yaml` and both analysis options. Comments that retold the code are
  gone, wordy ones are cut down to the reason they carry, the missing reasons
  are added (the offline-mode state machine, the upload timeouts, the CLI's
  exit codes, among others), every declaration has its doc comment, and the
  few that were in Russian are in English now. Comments that contradicted the
  code are corrected. The rule set consumers include lost its per-rule links
  and template noise (828 → 376 lines) but keeps the reason for every rule it
  disables. No code changes, apart from `intl` moving below `injectable` in
  `pubspec.yaml` for `sort_pub_dependencies`.

* `NavigationServiceRouter` and `UrlLauncherRouter` constructors are marked
  `@visibleForTesting`, like every other service of the package: getIt owns
  the instance, and a second one belongs in a test only.

* **The connection restore is announced once.** `NetworkServiceBase` flipped
  back to online only when its own `NetworkRestore` came back through the
  subject, which delivers asynchronously: two successes in flight — or a
  success and a ping — each found the offline mode still on and each
  announced a restore, and every screen with `ConnectionRestoreMixin`
  reloaded that many times. A ping while online announced one too. The state
  now flips at the moment of the decision, and a ping while online changes
  nothing.

* **The ping timer survives a re-prepared service.** A `NetworkServiceBase`
  disposed while offline and prepared again still counted itself offline, so
  a failed start-up ping skipped the timer and nothing brought the
  application back online but a lucky request. The timer now starts on every
  entry into the offline mode, and a disposed service no longer changes state
  when a ping in flight lands.

* **`EnabledPro` keeps the state of its child.** Toggling `isEnabled` swapped
  an `IgnorePointer` in and out around the child, which moved it in the tree
  and reset it — the text of a field, a scroll offset, a running animation.
  The wrapper now stays and only its `ignoring` flag changes.

* **`UrlLauncher.sendEmail` never throws**, like the other helpers: a failure
  is logged and answered with `false`. **`sendSms` encodes its text** — a raw
  `&`, `#` or `%` cut the message short.

* **A cipher key that could not be stored no longer costs the data.** When a
  locked keychain or an unavailable Android Keystore swallowed the write,
  `SecureStorageUtility` still handed out the new key, the boxes of the
  session were written to disk with it, and the next launch — with no key to
  read them — could not open them. The key is now read back after the write;
  when it is missing, `getCipher` returns `null`, the failure is logged, and
  `StorageService` keeps the boxes of that session in memory.

* **Uploads go through the application's client and stream from the file.**
  `RequestPostFormData` and `RequestPostFile` were sent with `request.send()`,
  a throwaway client of their own, so a client set through `client` — a
  wrapper that watches statuses for the whole application — never saw an
  upload. `RequestPostFile` also wrote the whole file into the request before
  sending it; the body is now read from the file while the client sends it,
  and a connection that fails to open never opens the file at all.

* **`LoggerConfigService` is registered eagerly** (`@singleton`). getIt runs
  the dispose hook of a lazy singleton only once somebody resolved it, and
  the top-level logging setters write around the service, so logging state
  set only through them leaked from one test into the next.

* **`pushPath(path:)`** replaces `pushNamed(routeName:)`, which has always
  taken a path, not a route name. `pushNamed` stays as a deprecated alias.

* **`popScreen` is `@awaitNotRequired`**: the future only tells when the pop
  is done, and a caller that just leaves the screen has nothing to wait for.

* **`getit_check`**: a getIt call in a `late` field initializer is a lazy
  edge — it runs on first access — and no longer turns a cycle into a false
  HIGH. `getIt.get<T>()`, `getIt.getAsync<T>()`, `GetIt.I<T>()`,
  `GetIt.instance<T>()` and `GetIt.I.get<T>()` are recognised beside
  `getIt<T>()`, so cycles written with them are no longer missed.

  **Three severities instead of two.** HIGH used to mean "at least one eager
  edge", and the report called every such cycle a guaranteed stack overflow —
  but a cycle with a lazy edge in it is created safely: the lazy call does not
  run while the participants are built. HIGH is now a cycle whose every edge
  is eager, the certain overflow; a mix of eager and lazy edges is MEDIUM,
  dangerous only when a constructor on the cycle calls a method that takes the
  lazy edge; lazy edges only stay LOW. Making one edge of a HIGH cycle lazy —
  the fix the hint gives — now takes the cycle out of HIGH. The exit code is
  unchanged: 1 on any cycle.

## 0.4.2

* **`ExpansionTilePro`** (`presentation/view/expansion_tile_pro.dart`) — an
  expandable row of a list: a title with a chevron, a body under it, and a
  hover highlight.

  The expanded state stays with the caller (`isExpanded` + `onToggle`): one
  list keeps a single row open at a time, another opens any number, and the
  row has no business deciding that. Everything an application owns — the
  chevron widget, the highlight colour, the corner radius, the title style,
  the duration — is a parameter, so the row brings no design system of its
  own.

  The highlight is the part worth the widget. It is painted as a layer of its
  own under the row and bleeds past it horizontally (`highlightBleed`), so the
  title never touches the edge of the fill while staying on the same vertical
  line as the rest of the block. Two conditions come with that: no ancestor
  may clip those edges (a list needs `clipBehavior: Clip.none`), and where
  there is no room outside — a modal, a column flush against the edge — the
  caller gives the row a padding of the same width for the highlight to take.

  The tap target is `EmptyButton`, not an `InkWell` of its own: no ripple, no
  focus fill left behind by a mouse click — a keyboard focus ring and nothing
  else. That is what a hover fill grown out of Material's own state layers
  gets wrong, and the widget test pins it down: the highlight covers the row
  including its vertical padding, and fades the moment the cursor leaves.

## 0.4.1

* **`isTouchInput`** (`core/utility/touch_input.dart`, re-exported from
  `core/service/platform_service.dart`) — whether the device the browser runs
  on accepts touch. The one signal that tells an iPad
  from a desktop Mac in a browser: Safari on iPadOS reports itself as macOS,
  so `defaultTargetPlatform` alone sends a tablet down the desktop branch —
  and an application already installed on that very device is then offered as
  a QR code there is nothing to scan with.

  Deliberately shipped as the measurement rather than the conclusion: no
  corrected `TargetPlatform` getter comes with it. A Mac with a touch screen
  answers `maxTouchPoints` the way an iPad does, and a wrong platform handed
  out as a fact is harder to notice than a coarse one — the same stance
  `currentPlatform` takes by staying nullable. The caller owns the verdict and
  owns making it degrade into something harmless.

  Outside the web the value is a plain `false`: not a claim about the
  hardware — a native build has nothing to correct.

## 0.4.0

* **`StoreService`** (`presentation/service/store_service.dart`) — the store
  page of the application, so every application on the stack opens it the
  same way. Named after the action rather than one reason for it: rating the
  app and taking a demanded update lead to the same page, so one service
  covers both. The in-app rating sheet is left out: the system shows it at its own
  discretion and does nothing once the user has rated the app or the quota is
  spent, while `isAvailable()` keeps answering true — a tap on an explicit
  «rate us» control has to land somewhere every time. `isAvailable` now covers
  macOS beside the mobile platforms, which the plugin has always supported,
  and `appStoreId` is set once on start-up rather than travelling with every
  call.

* **`UuidPro`** (`domain/utility/uuid_pro.dart`) — the random identifiers an
  application stores with its records. One `Uuid` instance for the whole
  application.

* **`KeyboardShortcutsPro`: the keys a browser on macOS scrolls a page with.**
  Cmd+Up/Down goes to the ends of the page, Option+Up/Down moves by a screen
  and Option+Left/Right does the same horizontally — none of which worked.
  `WidgetsApp.defaultShortcuts` answers with the web map whatever the host OS
  is, so Flutter's own Apple map never reaches a browser, and where it does
  apply it moves Cmd+arrow by a single line rather than to the ends of the
  page. The set is bound on the Apple platforms alone: the same combinations
  are Alt+arrow elsewhere, where Alt+Left/Right is the browser's own
  back/forward. Cmd+Left/Right stays unbound on purpose — every browser walks
  its history with it, and a key the application does not handle is left to
  the browser. `KeyboardScrollKind` gains `pageDown` beside `pageUp`. Pinned
  by `test/keyboard_shortcuts_pro_test.dart`.

## 0.3.9

* **Flavor names shortened to `Dev` / `Stage` / `Prod`.** The name is what the
  debug banner shows, and the ribbon is narrow: `Development` ran past its own
  corner and came out cut off. The logger prefix gets shorter with it.

* **`BannerPro`** (`presentation/view/banner_pro.dart`) — the corner ribbon
  that tells a non-production build apart, carrying the flavor name. It wraps
  the whole application, so no route can cover it, and brings its own
  `Directionality`: above the application there is none yet. On
  `FlavorProduction` it is the child alone.

* **`ClipboardService`** (`presentation/service/clipboard_service.dart`) — the
  system clipboard with a haptic cue on every copy: copied text gives no
  visual feedback of its own, so the tap has to be felt.

## 0.3.8

* **`navigation_service`: the pops and `currentRouteName` address the visible
  stack.** With the screens in a nested router — a shell route that holds a
  stack of its own — the root navigator holds one page, the shell, and the
  helpers spoke to the root: `popScreen` had nothing to pop there and silently
  did nothing, `popScreenForced` took the shell off and left an empty window,
  `popUntilScreenWithName` never found the name, and `currentRouteName` always
  answered with the shell. They now go through the top-most router, the way
  the system back button does (`maybePopTop`). A forced pop on the last page
  of a nested stack moves up to the page that holds it instead of emptying
  the stack, and `popUntilScreenWithName` pops in the first stack from the
  top that holds the name — scoped, so no stack is cleared on the way, and a
  name no stack holds is a logged no-op rather than a wiped root. An app with
  a flat root stack sees no difference; `popTopScreen` is now the same call as
  `popScreen`. Pinned by `test/navigation_service_test.dart`.

* **`ScrollActionPro`** is enabled only when it has something to move. The
  `isEnabled` inherited from the framework said yes to any client of the route
  controller and to a scrollable of any axis, while `invoke` needs exactly one
  position on the axis of the intent — the key was spent on standing still and
  nobody below got it. One lookup now serves both, and `KeyboardScrollAction`
  shares it instead of carrying a near copy.

* **`focusTopRoute(NavigatorState)`** (`presentation/utility/route_focus.dart`)
  puts the keyboard focus on the topmost route of a navigator — the recipe the
  README used to paste for the tabs of an `IndexedStack`, now a function.

* README: the *Web* section brought in line with the code — the held-key
  follow, the autoscroll mode that only the user ends, `PageFocusKeeper`,
  `focusTopRoute`.

* **`PageFocusKeeper`**: a new widget that keeps the keyboard working after a
  click on a link. A link of an application is a real `<a>` element laid over
  the widget (`RouteLink`), and the browser leaves its focus on that element;
  when the element then goes — the card was on the page the click navigated
  away from, or a lazy list recycled it — the browser drops the focus onto the
  body of the document. Flutter reads that `focusout` as the view losing the
  focus and parks its own focus on the root scope, which has no context and
  where no widget can take a key: page scrolling, Escape, every shortcut went
  dead until the next click anywhere (`widgets/view.dart`, `ViewFocusState
  .unfocused`). The document itself never left, though — and that is what
  tells this case from the user going to the address bar or to another tab.
  The widget checks exactly that (the document has the focus, its body holds
  it) and puts the focus back the way the next click would have: the root
  scope descends the chain of its last-focused children onto the scope of the
  topmost route. Wrap the application in it above everything else.

* **`KeyboardShortcutsPro`**: a held arrow now scrolls smoothly. The step of
  every press was animated, and an animation is a ticker of its own — a ticker
  reports zero elapsed time on its first tick, so the frame that started one
  left the page exactly where it was. A key repeating every two or three
  frames therefore spent every other frame standing still and made the
  distance up in a jerk (measured: `0, 50, 0, 50…` px per frame, and
  `0, 2.5, 8.2, 12.5, 13.2, 0, 63.5, 0, 0, 0` at the slower repeat rate).
  The presses now move an aim, and one ticker — started with the first press,
  stopped once the page arrives — draws the page after it with a critically
  damped pull whose strength follows the pace of the repeats. Every frame
  moves the page, the step holds steady (`25.4, 24.6, 25.4…` and
  `9.3…10.5` px for the same two rates), and the distance covered is
  unchanged: the page still ends exactly where the presses aimed it. The same
  change fixes the worst case of the old scheme — a key repeating *faster*
  than a frame (a fast system autorepeat) never got a single moving frame:
  the page stood still for the whole hold and jumped to the accumulated
  target on release.

* **`AutoScrollPro`**: the mode is now ended by the user alone. The cursor
  leaving the window and the window losing the focus both used to stop it —
  the first the more painful of the two, since aiming at the edge of a long
  list is the most natural way to leave the window at all. Neither does now:
  without fresh pointer events the aim simply stays where it was and the page
  keeps going, as the browser's own mode does; a click, the wheel or Escape
  ends it. The step is measured over a frame bounded at 100 ms, so the first
  frame back from a hidden tab — where the frames stop and the clock does
  not — carries one frame of scrolling and not the whole pause.

## 0.3.7

* **`AutoScrollPro`**: the hold on the browser's middle-button defaults now
  outlives the press that ends the mode. In 0.3.6 the hold was let go when
  the mode ended — inside the `pointerdown`, which the engine hands to the
  application synchronously — while the browser fires the `mousedown` and,
  on the release, the `auxclick` after it: the defaults that open the link
  were never prevented, and the click that ended the mode over a card still
  opened the card in a new tab. A middle press that begins under the mode is
  now held to its own `auxclick`, whatever the mode does meanwhile; a press
  that begins outside the mode is the browser's. Verified in Chrome with the
  browser's event order (`test/middle_button_default_test.dart`, runs with
  `flutter test --platform chrome`).

## 0.3.6

* **`AutoScrollPro`** holds off the browser's own answer to the middle button
  while the mode is on. A click was ending the mode and, over a card, opening
  the card in a new tab at the same time: the link is a real `<a>` element and
  the browser acts on it without asking the application. The default of the
  middle button (`mousedown`, `auxclick`) is now prevented in the capture
  phase for as long as the mode holds it — propagation is untouched, so the
  click still reaches the application and ends the mode.

## 0.3.5

* **`AutoScrollPro`** — middle-button autoscroll for the web: the press
  anchors the page, the mouse sets the direction and the speed, a click ends
  the mode. The browser gives it to a plain page for free and cannot give it
  here — Flutter draws into a canvas and the document holds no scrollable
  element of its own — so the mode is rebuilt over the application. The step
  goes out as the wheel does (a synthesized `PointerScrollEvent` at the
  anchor), so the framework picks the scrollable the user aimed at, keeps its
  physics and hands the movement to the parent when a nested list is over;
  with nothing scrollable under the anchor the route's primary position takes
  the step instead. While the mode is on the application stands behind a
  pointer block, so the click that ends it presses nothing.
* **`RouteLink`** takes the middle click from that mode: over a link the
  button is the browser's, which opens it in a new tab.
* **`ScrollActionPro`** replaces the framework's `ScrollAction` behind the
  arrows, PageUp/PageDown and the space bar, and `KeyboardScrollAction` joins
  it: a held key now scrolls a whole step per repeat instead of a fraction of
  one. The framework aims every press at the offset the page holds at that
  moment and animates there over 100ms with an eased curve, while the OS
  repeats a held key every 30–60ms — each repeat cancelled the previous
  animation in its slow opening and started another one from there, and the
  page crawled. A repeat now adds its step to the target the previous press
  aimed at, and the animation runs at the pace of the repeats, so the movement
  is continuous and ends with the key. A single press is unchanged. The
  scrollable is also looked up by the axis of the intent, so a page with a
  carousel in focus is no longer left unscrollable.

## 0.3.4

* **`HapticService`** — tactile feedback with a small semantic vocabulary
  (`selection`, `lightImpact`, `mediumImpact`, `longPress`, `success`,
  `failure`): a caller says what happened rather than how hard to buzz, so an
  application feels the same throughout and can be retuned in one place. The
  two-beat success and three-beat failure are composed here, since the
  framework offers single taps only. `longPress` fires on iOS alone — Material
  ink already answers a long press on Android with the platform's own buzz.
  Bound as a contract (`HapticServicePlatform`), so a view model takes it
  through the constructor and a test hands it a fake. Safe on every platform:
  one without a haptics channel is remembered after its first refusal and
  never asked again, so a per-tick cue cannot flood the log on desktop or the
  web.

## 0.3.3

* **`RouteLink`** takes external URLs as well: an `https://…` link gets
  `target="_blank"`, so the browser context menu recognises it and a
  modifier-click opens it in a new tab, while a plain click still goes to
  `onClick`. A path with a query (`/list?kind=category`) is no longer
  percent-encoded into `/list%3Fkind=category` — the router could not match it.

## 0.3.2

* **`EmptyButton`** draws a focus ring for keyboard-driven focus
  (`FocusHighlightMode.traditional`). The overlay colour is transparent by
  design, so the ink well's own focus highlight was invisible and a keyboard
  user tabbing through the page could not see where they were. The ring
  follows the new `focusBorderRadius` (default — a small rounding).
* **`unfocus()`** — and `UnfocusingTap` with it — no longer touches the focus
  when the primary focus already sits on a scope, i.e. a route with no
  focused field. Unfocusing a scope moves the focus one scope up, and on the
  web that killed keyboard scrolling after any tap on the page background:
  Flutter's scroll action looks the scrollable up from the focused node, and
  above the route there is nothing to scroll.
* **`KeyboardShortcutsPro`** — shortcut and action maps for `MaterialApp` that
  add Home/End (also with Ctrl) and Shift+Space page scrolling on top of
  Flutter's defaults; a focused text field keeps the keys.
* **`RouteLink`** — a tap target that is a real link on the web (`url_launcher`
  `Link`): URL on hover, Ctrl/Cmd+click and the middle button into a new tab,
  while a plain click stays with the in-app navigation. A plain `EmptyButton`
  elsewhere.
* README: a **Web** section on keyboard scrolling (`primary: true` on the one
  root scrollable per route, `PrimaryScrollController.none`, tab focus,
  `unfocus()`), links and the browser context menu.

## 0.3.1

* **`UrlLauncher.launchLinkViaLocation`** — navigates the current browser tab
  by assigning `window.location` directly, bypassing `window.open`.
  url_launcher's web implementation always passes the `noopener` window
  feature to `window.open`, and browsers with custom popup handling (Arc and
  alike) treat such a call as a popup request even with the `_self` target —
  the page detaches into a separate window, so a redirect flow (e.g. payment
  confirmation) returns into the wrong tab while the original one keeps
  hanging with stale state. A direct location assignment cannot create a
  browsing context by construction. Meant for web redirect flows leaving for
  another `https` page; `launchLinkInSameTab` stays for links handed over to
  the OS (custom schemes, `intent://`). On non-web platforms behaves as a
  plain default launch.

## 0.3.0

* **`UrlLauncher.launchLinkInSameTab`** — opens a link in the current browser
  tab. Made for the web links whose navigation is handed over to the OS
  (custom application schemes, `intent://`): the page and the application
  state stay in place, popup blockers are not involved and no dead empty tab
  is left behind. Deliberately skips the `canLaunch` check — the web
  implementation of url_launcher reports `false` for any non-standard scheme,
  while such links are exactly what this method exists for. On non-web
  platforms behaves as a plain default launch.

## 0.2.9

* **`ShareService.share` is now safe and returns `Future<bool>`.** When the
  Web Share API is unavailable on web (desktop Firefox, Chromium on Linux,
  insecure HTTP context), share_plus used to open the default mail client with
  the shared text — surprising UX at best, a silent no-op when no mail client
  is configured. That `mailto:` fallback is now disabled, the call never
  throws, and the result tells whether the share sheet was actually presented:
  on `false` the consuming app applies its own fallback (e.g. copy the link to
  the clipboard and show a toast). Dismissing the sheet still counts as `true`
  — the user made a choice, no fallback is due. On web an unavailable share is
  an expected browser state and is not logged; on other platforms the failure
  is logged inside the service, so callers need no try-catch of their own.

## 0.2.8

* **Breaking: the remote error sink now receives the stack trace.**
  `logErrorRemote` (and `LoggerConfigService.errorSink` behind it) changed from
  `void Function({required String error})` to
  `void Function({required String error, StackTrace? stack})`, and `logError`
  gained an optional `stack` that it forwards untouched. The sink used to get
  text only, which left a crash reporter nothing to group by: every reporter
  buckets incoming errors by their frames, so a sink with no trace has to
  synthesise one at the point of reporting and unrelated errors collapse into a
  single issue. `LoggingMixin.logNamedError` takes and forwards `stack` too,
  and the local console printer now shows it. Consuming apps must widen their
  sink signature — adding `StackTrace? stack` to it is the whole migration.

## 0.2.7

* Adds `extraExpectedErrorMap` to `RequestServiceBase.sendBase`, completing the
  per-call escape hatch that 0.2.5 left half-finished. Making
  `RequestType.expectedErrorMap` final was right, but only
  `expectedStatusList` got a way to be widened for a single call, so a service
  that attaches a cross-cutting handler to every request it sends — an
  outdated-client status, for instance — had no route left other than mutating
  the request. Entries passed here win over the request's own for the same
  status.

* Turns the experimental `unsafe_variance` off. It fires on the ordinary shape
  of a generic widget or view model that accepts a callback — a field typed
  `Widget Function(BuildContext, T, int)` puts `T` in a parameter position,
  which is unsound in theory and is what the entire Flutter builder idiom rests
  on in practice. No rewrite both keeps the API and satisfies the rule, so the
  only available response would be to silence it at every occurrence.

## 0.2.6

* **Fixes a regression from 0.2.5: logging configuration written before
  `getIt.init()` was silently discarded.** Moving the four logger globals into
  `LoggerConfigService` put their storage behind the service locator, but every
  consuming app configures logging as one of its first steps — it picks a
  flavor and sets `canLogSensitiveData` — and that runs *before* the container
  is initialised. The facade resolved an unregistered type, wrote nothing, and
  the value fell back to its `isDebug` default. A production flavor started in
  a debug build therefore kept logging request and response bodies after being
  explicitly told not to. The storage now lives in a module-level `LoggerState`
  that the facades read and write directly, so an early write always lands;
  `LoggerConfigService` remains the injectable handle and restores the defaults
  from its dispose hook, which is what keeps the state isolated between tests.

* Turns `specify_nonobvious_local_variable_types` off in the shipped
  `analysis_options.yaml`. Enabling it in 0.2.5 was a judgement made from this
  package's `lib/` alone, where it produced 2 findings; measured against real
  code it produces 73 in this package's own CLI tool and 614 in a consuming app.
  The house style annotates fields and signatures rather than every local, so at
  that volume the rule reports style disagreement and buries the findings that
  matter. Its property-level counterpart stays on — those types are API surface.
  The `ignore_for_file` this had forced into `getit_check.dart` is gone.

* Turns `discarded_futures` off as well, for the same reason and after an
  explicit check. It was enabled in 0.2.5 as "the synchronous half of
  `unawaited_futures`"; that claim does not hold. The pattern it was meant to
  catch — an `async` callback passed to `Map.forEach`, whose future is
  discarded, the very bug fixed in this release — is not reported by it, while
  a forgotten `await` inside an async body is already covered by
  `unawaited_futures`. In practice it flags `.cancel()` / `.close()` in dispose
  methods, Hive `.save()` and navigation calls: 32 hits in a consuming app,
  each a deliberate fire-and-forget in a synchronous function where awaiting is
  not possible. The `unawaited()` wrappers added in 0.2.5 are kept — they read
  as intent — but they are no longer mandatory.

* **BREAKING — adds `FlavorStage` to the `FlavorType` hierarchy.** Projects had
  been redeclaring the whole flavor set locally just to gain a staging variant,
  which left two parallel sealed hierarchies and a second "current flavor"
  holder alongside the package's own. Because `FlavorType` is sealed, any
  exhaustive `switch` over it now has to handle the new case — that surfaces as
  a compile error, so nothing changes silently.

## 0.2.5

* Fixes a false offline mode when the device is behind a VPN.
  `ConnectivityService.isConnectivityAvailable` used to white-list only
  `mobile`/`wifi`/`ethernet`. On iOS and macOS a VPN has no dedicated interface
  type and `connectivity_plus` reports it as `ConnectivityResult.other`, which
  fell outside the white-list — the app switched to offline mode on launch even
  though every request succeeded, then flapped back online on the first `200`.
  Availability is now "any transport other than `none`", which also covers
  `bluetooth` and `satellite`. Actual backend reachability is still decided by
  the ping in `NetworkServiceBase`, so the transport check stays a cheap gate.
* Fixes `ConnectivityService` and `NetworkServiceBase` going permanently deaf
  after a `dispose()`/`prepare()` cycle. Both cancelled their stream
  subscription without clearing the field, while `prepare()` bails out on
  `_subscription != null` — so the second `prepare()` silently did nothing.
  Reachable from `getIt.reset()` in tests and from hot restart.
* `NetworkServiceBase.dispose()` no longer disposes `ConnectivityService`: that
  is a `@lazySingleton` owned by getIt with its own `@disposeMethod`.
* `_deactivateOfflineMode()` now returns early when already online, mirroring
  the guard in `_activateOfflineMode()`. The ping timer is still cancelled
  first, so a stray timer cannot survive.
* **Fixes uploaded files silently going missing.** `_sendPostFormData` attached
  files inside `Map.forEach` with an `async` callback. `forEach` discards the
  futures it gets back, so `request.send()` ran before `MultipartFile.fromPath`
  had finished — the multipart body was sent with some or all files absent.
  Replaced with a sequential `for` loop.
* **Stops leaking error response bodies to the remote logger.**
  `logResponseError` was the only logger in `network_logger_service.dart` that
  appended `response.body` without checking `canLogSensitiveData`, and in
  release `logError` forwards to the remote sink. Error bodies routinely carry
  tokens, emails and an echo of user input.
* `loggerUserId` is now attached to errors in release too. The check sat inside
  the `isDebug` branch, so the id was added only where it was least useful and
  omitted from every remote report.
* Removes a crash-on-launch path in `SecureStorageUtility`. After generating a
  cipher key it re-read the value and force-unwrapped the result; a locked
  keychain or an unavailable Android Keystore turned that into a null-check
  exception. The generated key is now returned directly.
* **BREAKING.** `RequestType.expectedStatusList` and
  `RequestType.expectedErrorMap` are now `final`. To accept extra statuses for
  one call, pass `extraExpectedStatusList` to `RequestServiceBase.sendBase`
  instead of writing into the request — it is a per-call concern, and mutating
  a shared request object as a state flag is what the old callers did.
* **BREAKING — the package had two disagreeing definitions of success.**
  `ResponseEntity.isOk` meant any 2xx, while `RequestType.expectedStatusList`
  defaulted to `[200]` alone, so a `201 Created` from a POST — or a `204` from a
  DELETE — was routed to `NetworkUnexpectedResponse` even though `isOk` called
  the very same reply a success. The default is now an empty list, read as "any
  2xx". A non-empty list keeps its old meaning and is matched exactly, so every
  call site that pins statuses explicitly is unaffected;
  `extraExpectedStatusList` is additive on top of either and never narrows what
  is accepted. `RequestType` no longer imports `dart:io` — the `HttpStatus`
  constants in the defaults were its only use. The stale
  `ResponseEntity.isNotOk` comment ("every code except 200 & 201") is corrected.
* **BREAKING.** `flavor` now throws a `StateError` when read before it was set,
  instead of logging and falling back to `FlavorProduction()`. A forgotten
  `ApplicationBase.prepare` used to point debug builds at the production
  backend and production analytics.
* `RequestServiceBase` now releases its `http.Client`: the `client` setter
  closes the instance it replaces, and a new `dispose()` closes the current one.
  Previously the client and its keep-alive pool lived for the whole process.
* Drops two dead headers from web multipart uploads:
  `Access-Control-Allow-Origin` is a *response* header and does nothing on a
  request, and the manual `Content-Type` is overwritten by `MultipartRequest`
  in `finalize()` with the generated boundary. `Cache-Control` is kept.
* `.fvmrc` is no longer listed in `.gitignore` — it pins the Flutter version and
  is (and must stay) tracked.
* **The shipped `analysis_options.yaml` now covers the complete rule set of the
  pinned SDK.** It was audited against the linter registry of Dart 3.12.2: all
  224 stable and 10 experimental rules are listed, none of the removed or
  deprecated ones are. Rules that stay off are now written out as `false` with
  the reason next to them instead of being absent, so the file answers "why
  isn't this on?" without a trip to the docs. Notable changes:
  * All seven `TODO(Alex): need to dive deeper` markers are resolved.
    `discarded_futures`, `avoid_types_on_closure_parameters` and
    `no_literal_bool_comparisons` are on; `diagnostic_describe_all_properties`,
    `always_put_control_body_on_new_line`,
    `avoid_classes_with_only_static_members` and `omit_local_variable_types`
    stay off with a written rationale.
  * The "Incompatible rules: always_specify_types" notes on
    `avoid_types_on_closure_parameters` and `omit_local_variable_types` were
    stale — `always_specify_types` is disabled, so nothing was blocking them.
  * `no_runtimeType_toString`, `prefer_for_elements_to_map_fromIterable` and
    `prefer_iterable_whereType` were listed under their old camelCase spelling,
    which the analyzer treats as an alias of the canonical lowercase name. The
    duplicates are gone.
  * Experimental rules are now marked `# Experimental`, so the ones outside the
    stability guarantee are visible at a glance.
  * `public_member_api_docs` is enabled. The project rule that every
    declaration carries a `///` comment is now checked by the analyzer instead
    of resting on discipline. Its old note justified the rule being off by
    pointing at `package_api_docs`, which no longer exists in the SDK. Six
    class- and mixin-level comments were missing and have been written.
* **Offline mode now engages on web.** A connection that cannot be made is
  reported by `package:http` as a `ClientException` there, never as a
  `SocketException`, so on web such a failure fell through to the generic catch
  and surfaced as `NetworkUnexpectedError` — nothing crashed, offline mode
  simply never turned on. `sendBase` and `catchRedirect` now handle
  `ClientException` the same way as a lost socket. The `dart:io` import is
  fine on web and the stale "get rid of it?" to-do is replaced by a note
  explaining why: dart2js ships a stub, only the `HttpStatus` integer constants
  and caught exception types are used, and every `Platform` member in
  `platform_service.dart` sits behind a `!isWeb` short-circuit.
* Local console logging is now controlled by `isLocalLoggingEnabled` instead of
  being hard-wired to `isDebug`. A release build still prints nothing by
  default, but the switch can be flipped to investigate an issue on a real
  device. The duplicated web output is gone: the `logger` package writes through
  `print`, so a single call already reaches the browser console and the tooling
  console — the extra `print` was a second write to the same channel, not a
  second destination.
* `logTokenEmptyError` reports through `logError` instead of `logInfo`.
* Removes the force-unwrapped `actualRouter!` from all ten helpers in
  `navigation_service.dart`. A missing router was logged by `actualContext` and
  then immediately crashed on the `!`; navigation is now skipped with an error
  entry instead.
* The four mutable logger globals (`loggerUserId`, `canLogSensitiveData`,
  `logInfoRemote`, `logErrorRemote`) moved into an injectable
  `LoggerConfigService`. They survived `getIt.reset()` and leaked between
  tests. The top-level names are kept as facades, so no call site changes; the
  facades fall back to defaults while the service locator is not yet ready.
* `ConnectionRestoreMixin` no longer stores its subscription in a `late` field:
  calling `disposeConnection()` without a preceding `prepareConnection()` threw
  a `LateInitializationError`. `prepareConnection()` is now idempotent and
  `disposeConnection()` clears the field so a later prepare can re-subscribe.
* `AccessVM` now implements `ValueListenable<bool>`, so screens can consume it
  through a `ValueListenableBuilder` like the rest of the project's state. It
  stays a `ChangeNotifier` on purpose — `auto_route` takes the instance as
  `reevaluateListenable`, and `needNotify: false` has to be able to update the
  flag without waking the router, which a plain `ValueNotifier` cannot do.
  Repeated writes of the same value no longer notify.
* **BREAKING.** `currentPlatform` returns `AvailablePlatform?` and yields `null`
  on an unrecognised host instead of silently answering `android`.
* `SafeService` renames its generic parameter from `Type` to `T`, which stopped
  it shadowing the built-in `Type` and removed both
  `// ignore: avoid_types_as_parameter_names` suppressions.
* Adds a GitHub Actions workflow: dependencies, a check that the committed
  generated sources match a fresh `build_runner` run, `dart format`,
  `flutter analyze --fatal-infos` and `getit_check`. It could not exist before
  — `.gitignore` excluded the whole `.github` directory, so no workflow could
  be committed.
* Fixes the code that the newly enabled rules flagged: intentional
  fire-and-forget calls in `StorageService`, `ConnectivityService`,
  `NetworkSubject`, `LifecycleService` and `NetworkServiceBase` are wrapped in
  `unawaited()`, non-obvious property and local types are annotated, redundant
  closure parameter types and an `async` without `await` are dropped.

## 0.2.4

* Updates minimum supported SDK version to Flutter 3.44.4/Dart 3.12.2.
* Updates all packages to actual versions. Key upgrades and migration notes:
  * **injectable 2.7 → 3.0 / injectable_generator 2.12 → 3.1.** The removed
    `includeMicroPackages` and `usesNullSafety` options are gone — micro-packages
    are wired explicitly through `externalPackageModulesBefore` /
    `externalPackageModulesAfter` (already how this package is consumed, so no
    change on the consumer side). The regenerated `service_locator.module.dart`
    no longer carries the leading `//@GeneratedMicroModule` marker comment (it
    belonged to the old discovery mechanism). injectable_generator now caps
    `analyzer` at `<14.0.0` and requires Dart `>=3.12.0`; a new
    `allowMultipleRegistrations` flag is available.
  * **analyzer 9 → 13.** Major AST restructuring for primary-constructor
    support: `ClassDeclaration.name` → `namePart.typeName`,
    `ClassDeclaration.members` → `body.members`, and `NamedExpression` →
    `NamedArgument` (`.name.label.name` → `.name.lexeme`, `.expression` →
    `.argumentExpression`). The `getit_check` executable was migrated to the new
    API. Pinned to `^13.0.0` because injectable_generator does not yet allow
    analyzer 14.
  * **build_runner 2.10 → 2.15.** Builders are now AOT-compiled and the
    `--delete-conflicting-outputs` flag was removed (its behaviour is the default
    now), so the build command is simply `dart run build_runner build`.
  * **share_plus 12 → 13.** Breaking only in platform/dependency requirements
    (Flutter ≥ 3.41.6, Dart ≥ 3.11, win32 6.x); the
    `SharePlus.instance.share(ShareParams(...))` API is unchanged.
  * Minor bumps: connectivity_plus 7.0 → 7.2, cross_file 0.3.5+2 → 0.3.5+4,
    flutter_secure_storage 10.0 → 10.3, get_it 9.2.0 → 9.2.1,
    hive_ce 2.19.1 → 2.19.3, logger 2.6 → 2.7, meta 1.17 → 1.18,
    url_launcher_android 6.3.30 → 6.3.32.
* Dropped the deprecated/removed `avoid_null_checks_in_equality_operators`,
  `prefer_bool_in_asserts`, `prefer_final_parameters` and
  `use_if_null_to_convert_nulls_to_bools` rules from the shipped
  `analysis_options.yaml`.

## 0.2.3

* **BREAKING — DI moved to injectable.** The package now registers its own
  services through an injectable micro-package module
  (`ApplicationBasePackageModule` in `service_locator.module.dart`) instead of
  the manual `ServiceLocatorBase.prepare()` (class removed). Consumers wire it
  via `externalPackageModulesBefore: [ExternalModule(ApplicationBasePackageModule)]`
  in their `@InjectableInit`. `ApplicationBase.prepare()` no longer registers
  dependencies — it is now a post-DI step (flavor + `LifecycleService.prepare()`)
  and must be called AFTER the consumer's `getIt.init()`.
* `NavigationServicePro` — injectable facade over the `navigation_service.dart`
  helpers (`push` / `replace` / `replaceAll` / `navigate` / `pop` / `popForced`
  / `popUntilRouteName` / `currentRouteName`) so view models depend on a
  contract instead of the global-`navigatorKey` functions and navigation
  branches can be tested with a recording fake. Contract lives in
  `navigation_service_pro.dart`, the `NavigationServiceRouter` implementation in
  `navigation_service_router.dart`. Registered by the package's injectable
  module as `@LazySingleton(as: NavigationServicePro)`.
* `UrlLauncherPro` — injectable facade over the static `UrlLauncher` (`open` /
  `sendEmail` / `call` / `sendSms`) for the same testability reason. Contract
  lives in `url_launcher_pro.dart`, the `UrlLauncherRouter` implementation in
  `url_launcher_router.dart`. Registered by the package's injectable module as
  `@LazySingleton(as: UrlLauncherPro)`.

## 0.2.2

* `catchRedirect` now in try/catch with the same behaviour as a base sender.
* `getit_check` cleared from warnings.

## 0.2.1

* `getit_check` executable added — static analyzer that scans `lib/` of the
  consuming project, finds classes registered via `injectable` annotations
  (`@lazySingleton` / `@singleton` / `@injectable` and their constructor forms
  `@LazySingleton(as: X)`, ...), collects every `getIt<T>()` call inside them
  and reports cyclic dependencies ranked by severity (eager vs lazy edges).
  Run from your project root: `dart run application_base:getit_check`
  (add `--verbose` to dump every registered class with its outgoing edges).

## 0.2.0

* Offline mode now confirms backend reachability before switching back online
  after connectivity returns, with serialized ping checks and restore logs.
* New `NetworkConnectionAvailable` network event added - network interface 
  is available, but backend availability is not confirmed.

## 0.1.9

* `NetworkRequestTimeout` removed — request timeouts are now treated as a
  loss of connection and emit `NetworkConnectionLost` directly. This lets
  the offline mode activate even for silent/background requests without an
  extra reachability check.
* `NetworkServiceBase`: removed timeout-triggered ping fallback that became
  redundant after the change above.

## 0.1.8

* `RequestServiceBase`: request timeouts (`shortTimeout`, `normalTimeout`,
  `longTimeout`) are now overridable getters on the base class itself.
  `RequestTimeoutService` removed — subclasses can tune timeouts directly.
* `RequestServiceBase`: any `SocketException` (including DNS lookup failures
  while Wi-Fi reports as connected) now emits `NetworkConnectionLost` so the
  offline mode is activated automatically.
* `NetworkServiceBase`: on `NetworkRequestTimeout` performs a short reachability
  ping and activates the offline mode if it fails — covers iOS where blocked
  DNS surfaces as a timeout instead of a socket exception.
* `NetworkServiceBase`: background ping period is now configurable via the
  overridable `pingPeriod` getter. Default value bumped to 30 seconds.

## 0.1.7

* **previousState** added to **LifecycleService**
* Double "Request" in network logger fixed

## 0.1.6

* Updates minimum supported SDK version to Flutter 3.38.7/Dart 3.10.7
* Updates all packages to actual versions
* **catchRedirect** added
* **sendEmail** improved
* **OpacityPro** added
* **EnabledPro** added
* **StringExtension** added with two functions: **asUri** and **capitalized**

## 0.1.5

* **currentRouteName** added
* **navigatePath** added
* **popTopScreen** added

## 0.1.4

* Navigate functions fixes and improvements
  * root router changed to actual context router to provide right behaviour
  * **AuthenticationGuard -> onNavigation** reworked
  * **AccessVM** improvement and simplified - it's fully automatically now

* Breaking changes:
  * **router** changed to **actualRouter**
  * **router** removed from **ApplicationBase -> prepare**
  * **openDefaultScreen** removed
  * **needNotify** parameter removed from **AccessVM -> revokeAccess**

## 0.1.3

* Updates minimum supported SDK version to Flutter 3.35.4/Dart 3.9.2
* Updates all packages to actual versions
* Package versions store rebased from refs to tags
* **logImportant** and **logNamedImportant** functions added

## 0.1.2

* **RequestPostFile** added to uploading file as binary data using octet-stream
(tested only for Android and iOS for now)

## 0.1.1

Breaking changes:

* **logSensitive** renamed to **canLogSensitiveData** and improved
* **RequestPostWithFiles** renamed to **RequestPostFormData** and improved

## 0.1.0

* **ShareService** based on [share_plus](https://pub.dev/packages/share_plus)
* Some unified widgets added
  * EmptyButton
  * UnfocusingTap

## 0.0.9

* Updates minimum supported SDK version to Flutter 3.32.2/Dart 3.8.1
* Updates all packages to actual versions

## 0.0.8

* **PATCH** request type added
* Success response HTTP status code is now from 200 to 300, not only 200 and 201

## 0.0.7

* **StorageService** based on 
[flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage) 
and [hive_ce](https://pub.dev/packages/hive_ce)
* **UrlLauncher** based on [url_launcher](https://pub.dev/packages/url_launcher)
* **LoggingMixin** added

## 0.0.6

* Updates minimum supported SDK version to Flutter 3.24.5/Dart 3.5.4
* Updates dependencies

## 0.0.5

* Response + RawDataEntity = **ResponseEntity**
* **NetworkCustomEvent** added

## 0.0.4

* **LifecycleService** is now with **AppLifecycleState** listener
* **RequestPostWithFile** is now web-compatible but requires XFile instead of 
local file path
* In **RequestServiceBase** added parameter **logSensitive** to send or not to
send sensitive data in logger (instead of private **_sendSensitive** parameter)
* **onUnauthorized** -> **notifyUnauthorized**
* Logger events in debug mode won't be sent to remote logger anymore
* Error in response will be logged in remote logger with response body despite
**logSensitive** parameter
* Network logger functions cleared
* **ConnectionRestoreMixin** migrated from Presentation layer to Domain

## 0.0.3

* Updates dependencies

## 0.0.2

* API interaction based on [http](https://pub.dev/packages/http)
* Online / offline state change checker

## 0.0.1

* **Analysis options**
* **Flavors**
* **GetIt** based on [get_it](https://pub.dev/packages/get_it)
* **Logger** based on [Logger](https://pub.dev/packages/logger)
* **Navigation utilities** based on [AutoRoute](https://pub.dev/packages/auto_route)
