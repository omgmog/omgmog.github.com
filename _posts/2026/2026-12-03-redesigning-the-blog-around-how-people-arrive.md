---
title: Redesigning the blog around how people arrive
tags: [site-related, design, indieweb]
category: blog
comments_issue: 179
syndication:
  - https://indieweb.social/@omgmog/117721632811821488
  - https://social.omgmog.net/2026/ive-finished-unifying-the-design-of-my
---

It's been about a month since I unified the design of my sites, and I'm only now writing it up. [My main domain](https://omgmog.net), [this blog](https://blog.omgmog.net), and [my social feed site](https://social.omgmog.net) now share one design. I last had a go at this in 2022, and progress stalled for one reason or another, so it's nice to say it's finished. The difference this time was designing all three together, instead of building one and trying to make the other two match it.

<!-- more -->

## How the sites fit together

Each site has its own job, and each is built and hosted differently. omgmog.net is who I am and what I make, a Jekyll site on my own VPS. This blog is where the longer writing lives, another Jekyll site, built in [GitHub Actions](/post/moving-to-github-actions-and-adding-txt-posts/) and hosted on GitHub Pages. Social is for the quick stuff (notes, links and videos that don't need a whole post), and runs on [Known](https://withknown.com/), also on my VPS, which I keep upgradeable with [plugins instead of patches](/post/plugins-instead-of-patches/).

All three share the same [styles](https://github.com/omgmog/site-assets), and the two Jekyll sites share a [theme](https://github.com/omgmog/omgmog-theme-jekyll). Both are on GitHub if anyone's curious how it's built.

## How people arrive at my blog

The bigger change is on the blog, which now has proper categories and better signposting, built around the two ways people turn up.

Most people land on a single post, usually via [RSS]({{ '/feed.xml' | relative_url }}) or [Mastodon]({{ site.data.author.urls | where: "label", "Mastodon" | map: "link" | first }}). If they stick around, it's because the page made it easy to find another. So every post now says where it sits, with a category and a card beside it showing the posts around it. In a series, that card becomes the series timeline. Further down are related posts and posts that link to this one. Beside it are recent posts and the other categories, for anyone who wants a look around.

The other way in is the blog's index, which used to be a list of whatever I posted last. Few people arrive that way, and for those who do, ten recent posts says very little about [22 years of writing](/post/archive-archaeology/). It's now a curated Start here page. A cluster of category badges, sized by post count, is at the top, followed by a handful of hand-picked threads that each open with the post I'd read first, and tiles for the smaller topics. Someone who doesn't know what they're after can pick a thread that sounds interesting and start with a post I know holds up.

{% include posts/start-threads.html %}

## A year of changes

The redesign is only the visible part. Every post now has a [plain text version](/post/moving-to-github-actions-and-adding-txt-posts/) and its [own Open Graph image](/post/giving-every-jekyll-post-its-own-open-graph-image/), builds are [faster on Jekyll 4](/post/chasing-build-speed-on-jekyll-4/), and my GitHub Actions make [less commit noise](/post/reducing-github-action-commit-noise/).

Webmentions have changed too. I [baked them into the build](/post/baking-webmentions-into-the-build/), [sent them on deploy](/post/sending-webmentions-on-deploy/) and [enriched the ones from other platforms](/post/enriching-webmentions-from-third-party-platforms/), then pulled back on privacy. Only mentions from someone's own site show in full. Replies from Mastodon, Bluesky and the like show as a host and a link, while likes, reposts and bookmarks are just counts, and avatars are now a coloured initial rather than a hotlinked image.

If something looks broken, let me know.
