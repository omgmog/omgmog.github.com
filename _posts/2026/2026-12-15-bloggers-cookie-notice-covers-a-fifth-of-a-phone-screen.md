---
title: Blogger's cookie notice covers a fifth of a phone screen
category: design
tags: [ux, design, web-development]
comments_issue: 180
syndication:
  - https://indieweb.social/@omgmog/117790078034276454
  - https://social.omgmog.net/2026/i-used-to-close-any-blogger-blog
---

Most of the blogs I read these days come from [small web](/post/finding-the-small-web-in-a-loud-internet/) lists, and a lot of them are on Blogger. Open one on my phone and there's often a grey cookie notice across the top. I used to close the tab. I never tapped "Got it". I just left.

For a long time I'd have called that a quality filter. A blog that greeted me with a stock cookie notice sat on a platform that didn't care, run by someone who didn't look. Then I realised the notice isn't the author's. Blogger puts it on every blog it hosts. I wanted to know how much of the screen I'd been closing tabs over.

<!-- more -->

## How much screen it takes

On a phone in the UK or EU, the cookie notice on a Blogger blog takes up about a fifth of the screen. It's pinned there, so scrolling doesn't shift it.

{% include posts/figure.html src="2026-12/blogger-cookie-notice-grid.png" alt="A grid of 100 phone screenshots of Blogger blogs, 20 across and 5 down, grouped by what the grey cookie notice does: along the top, along the bottom, shrunk on pages that look like desktop sites, and under a full-screen consent dialog" %}{:.center}

I pointed a script at 100 Blogger blogs from the [Kagi Small Web](https://kagi.com/smallweb) list and loaded each one as a phone. The notice showed on every one that loaded. Ten had no responsive layout, so the phone scaled the whole desktop page down and the notice shrank with it. On most of the others it sits at the very top, and the full version of my script flagged it overlapping the title on nearly all of those.

Some themes pin it to the bottom instead. That keeps it off the title, but it's still a fifth of the screen.

Some blogs had other overlays alongside it, which left the page unreadable.

That fifth is measured against the full screen. Once the status bar and browser toolbars take their share, the notice is closer to a quarter of what's left.

{% include posts/figure.html src="2026-12/blogger-cookie-notice-with-browser-chrome.png" alt="Five phones side by side, each showing a different Blogger blog with the status bar and address bar visible. On every one the grey cookie notice fills the top quarter of the visible page" %}{:.center}

The core of the script, stripped back. First pull the Blogger hosts out of the list:

```sh
grep -oE '[a-z0-9-]+\.blogspot\.com' smallweb.txt | sort -u > hosts.txt
```

Then load each one in a headless browser mimicking an iPhone and measure the notice:

```js
const { chromium } = require('playwright');
const { readFileSync } = require('fs');

const hosts = readFileSync('hosts.txt', 'utf8').split('\n').filter(Boolean);
const userAgent =
  'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) ' +
  'AppleWebKit/605.1.15 (KHTML, like Gecko) ' +
  'Version/17.0 Mobile/15E148 Safari/604.1';

(async () => {
  const browser = await chromium.launch();
  for (const host of hosts) {
    const page = await browser.newPage({
      viewport: { width: 390, height: 844 },
      userAgent,
    });
    await page.goto(`https://${host}/`);
    const notice = await page
      .waitForSelector('#cookieChoiceInfo', { timeout: 8000 })
      .catch(() => null);
    const box = notice && (await notice.boundingBox());
    console.log(host, box ? `${((box.height / 844) * 100).toFixed(1)}%` : 'no notice');
    await page.close();
  }
  await browser.close();
})();
```

## The author might not know the notice is there

The notice only shows for visitors in the EU and UK. Someone writing from outside Europe can run a Blogger blog for years and never see the notice their European readers get across the top of every post.

Owners can change the wording or switch it off, but none of the blogs I saw it on had. I'd guess most owners don't know there's anything to fix.

So the wrong person pays for it. The reader gets a worse first impression, and the author takes the blame for a default they never chose and may never have seen. It's made me rethink my own habit. When I closed a tab because of that notice, I was marking someone down for a platform's decision. Blogger is free and it's been around since 1999, and plenty of careful, long-running writing sits there.

Dismissing it on one blog does nothing on the next. When I clicked "Got it" on three blogs, each one wrote a single cookie, scoped to that blog's own address and good for a year. On a different Blogger blog in the same session, the notice came straight back. Browsers treat every `blogspot.com` blog as its own site (it's on the [Public Suffix List](https://publicsuffix.org/)), so every Blogger blog starts from scratch.

I'd like the default to be smaller and get out of the way. A compact strip with the same two links does the same job in a fraction of the space. Pinned to the bottom is better than the top, because it leaves the title alone. A notice that scrolls away with the page is better again, since it takes up room on arrival and then the reader gets the rest back. Even a rule that it never takes more than a tenth of the screen would fix most of what I saw.

{% include posts/figure.html src="2026-12/blogger-cookie-notice-ideal.png" alt="Two phones showing the same Blogger blog. On the left, the current grey cookie notice covers the top of the page and the blog title. On the right, a slim strip pinned to the bottom holds the same notice in white text on a dark background with a large 'Got it' button, and the title is fully visible" %}{:.center}

## What I couldn't check

I can't prove this costs blogs readers. I used to close tabs because of it and suspect I'm not alone, but that's a hunch, not data. The blogs were mostly technical ones on older templates.

The numbers are rough. I used a headless browser at an iPhone-sized screen, and a handful of blogs on Pixel-sized and narrower Android screens put the notice at roughly a fifth to a quarter. The fifth applies to the pages that scale to a phone, 90 of the 100.

I also only looked from the UK. [Blogger's help page](https://support.google.com/blogger/answer/6253244) says EU visitors get the notice too, but I couldn't check anywhere else, and country aliases like `.co.uk` redirected me back to `.com`, which Blogger has done for years.

## Where that leaves me

I've stopped reading the grey notice as a quality signal when I go looking for the small web. It says nothing about the writer. Next time I'll tap "Got it" and see what's underneath. If I wrote on Blogger I'd want to see my blog on a phone from the UK or EU, because it's what a lot of readers see first.

{% include posts/figure.html src="2026-12/blogger-cookie-notice-side-by-side.png" alt="The two notices at the same scale, vertically centred. On the left, Blogger's current grey notice with six lines of small text and Learn more and Got it links, 181 pixels tall on a phone. On the right, the proposed notice: three lines of white text on a dark background, an underlined Learn more link and a large Got it button, 81 pixels tall" %}{:.center}

And to whoever designs this at Google, ship the strip in the mockup above, and let one tap cover every Blogger blog, since you serve it on all of them. Showing owners the notice on their own blog, wherever they are, would help too.
