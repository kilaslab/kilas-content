# Publishing through a signed-in browser (only on the owner's explicit go)

Publishing is the owner's step. When the owner explicitly says to post a specific piece
("posting", "share sekarang"), post that piece only, with the text in `publish.md`.

## Instagram web (tested 2026-11-09, ego-browser)

1. Create → Post → "Select from computer" → all slides at once (`preview/slides/*.png`).
2. Crop: the default is 1:1 and cuts a 4:5 slide; set **4:5** (crop icon, bottom left) and
   look at the frame before "Next".
3. Caption from `copy.md`; check the counter (≤2,200). End the pasted caption with a space so
   the hashtag/mention suggestions close: while they are open, the next click picks one and
   rewrites the last hashtag (a reel's "#adminolshop" became a longer suggested tag, 2026-11-11).
   Never press Escape in the Create new post dialog: it opens "Discard post?" (pick Cancel).
4. **Share to**: Threads and the owner's personal Facebook are on by default. Turn both off
   for this post; on the Facebook prompt choose "Don't share this post" (never change the
   owner's global setting). Threads gets its own text, posted separately.
5. Accessibility → alt text per slide from `publish.md`. Fill each field by clicking it, then
   read every field back; scripted fills can land in the wrong field. Address the fields by
   `input[aria-label="Alt text"] >> nth=N`, never by placeholder: a field's placeholder empties
   once it has text, so a placeholder selector skips a field after every fill (19 Nov 2026: texts
   2 to 6 landed in fields 3, 5, 7, 9, 11). Select all and delete before each paste, so a refill
   replaces the text, and check each thumbnail beside its field matches the slide.
6. AI label: only for realistic AI photos or video; a 3D mascot does not need it.
7. Screenshot the final screen. Share (or Schedule content) only as the owner chose.
8. Open the profile, confirm the newest post and its caption, record the link in
   `publish.md`, set the brief status to `terbit`.

## Aside (`aside repl`, tested 2026-12-08)

Use this when the owner asks for Aside. `aside guide repl` holds the API.

- Find the signed-in profile first: `aside host profiles --host local`, then open the brand's
  profile page with `--profile <id>` and look for "Edit profile". A profile that shows "Log in"
  is the wrong one.
- Each one-shot `aside repl --file` command has its own session folder, removed when the command
  ends, and `setInputFiles` refuses a path outside it. Write the slides into that folder from
  base64 in the script. Then upload, set the 4:5 crop and click "Next" to the caption screen in
  the same command. If the files are gone before that, "Next" on the Crop screen does nothing.
- A tab opened with `openTab()` closes with the command. Attach the dialog's tab again in each
  later command (`listBrowserTabs()` then `attachBrowserTab()`).
- Refs change with every snapshot. Read the ref from a fresh snapshot of `[role="dialog"]` in the
  same command that clicks it.
- Caption: click the textbox, then `keyboard.insertText()` per line and `Enter` between lines.
- Alt text: `locator('input[aria-label="Alt text"]').nth(N).fill(text)`, then read all values back.
- Each "Share to" switch opens a second dialog ("Stop sharing to ...?"). A snapshot limited to the
  first `[role="dialog"]` does not show it. List every dialog after each switch and choose
  "Don't share this post".
- After "Share", wait for "Your post has been shared", then read the caption and alt text back
  from the live post.

## Before any post on a brand's account

`python3 <skill>/scripts/gate.py <item> require post --platform <name>` exits 0 and you have
read what it printed: the lessons of the tools and process areas (the Escape rule was on
file and still broken once, because this page was not re-read before posting) and the Reels
already published. A date moved forward changes the order: check that the Reel before this
one is not the same kind, at posting time and not only in the plan.

A still item (carousel, single post, thread) needs fewer gates: for a carousel, the partner
round (`gate.py <item> pass partner --evidence partner/round1.md`); for every still item, the
owner's go per platform (`pass go-instagram --by owner --quote "<their words>"`), recorded only
after the owner says to post that piece there. Approving a preview is not that go.

## Instagram Reels from a video (tested 2026-11-16)

1. Create → Post → set the MP4 on the hidden file input → "Video posts are now shared as
   reels" → OK.
2. Crop: choose **Original** (keeps 9:16); look at the frame before "Next".
3. Edit: the cover defaults to frame 0. For another cover, set a 1080×1920 JPG on the dialog's
   image file input ("Select from computer"; the input is in the DOM, no file chooser needed)
   and look at the preview; check the trim shows the full length.
4. Caption from `publish.md`, pasted with a trailing space (see feed step 3); read the field
   back, and again right before Share. Share to Facebook off, schedule off.
5. Accessibility: Reels on the web has no alt-text field, only auto-generated captions; turn
   those on. Keep the alt text in `publish.md` for the app.
6. AI label: on when the video carries a synthetic voice or realistic AI footage (Meta asks
   for it on realistic AI audio); say so to the owner, who can switch it off from the
   post's ··· menu.
7. Share, wait for "Your reel has been shared", open `/<handle>/reels/`, open the newest
   reel, confirm the caption, record the link.

## Threads web

New thread → topic ("Community or topic": type it, pick the suggestion; replies inherit it) →
first post → "Add to thread" for each reply → media icon on the post that
carries `media: slides` (or the video: set it on that post's own file input, the second one
in a two-post thread) → read back every post's text and the media count → Post → open the
profile and record the link.

- A link in the text (a source such as `tencent.com`) turns into a preview card that takes
  the media button's place, one card per link. Close each card (× on the card) before
  attaching the slides, then count the attached images.
- ego-browser (2.2, Nov 2026): `text="Add to thread"` (quoted, exact) clicks it, and
  `loc=role:button[name="Next"]` a dialog button; chains such as `div[role=dialog] >> text=...`
  are rejected (`>> nth=N` is the only chain). Focus the newest `[contenteditable=true]` in
  `page.evaluate()` and paste with `keyboard.paste()`, which keeps line breaks.
- Threads on the web has no AI label and no alt text for video; "Post options" holds who can
  reply and cross-posting (leave it off).
- Instagram's file input: `page.setInputFiles("input[type=file]", [path])` works on the hidden
  input; fall back to `page.waitForFileChooser()` and "Select from computer" if it does not.
