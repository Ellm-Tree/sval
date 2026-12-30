---
title: Fix a site that doesn't work in Sval
description: Have Sval tell a site you're using Chrome when the site blocks other browsers or doesn't work properly in Sval.
---

If a site blocks Sval or doesn't work properly, turn on Identify as Chrome. Sval
then tells the site you're using Chrome, which can get the site working.

You're filling out a form on a government site, and a message says to come back
in Chrome. Another site never mentions Chrome, but nothing happens when you
select a button.

## Steps

1. On the site, select the **Site settings** button in the address bar.
2. Under Compatibility, turn on **Identify as Chrome**.

The tab reloads, and the site sees Chrome from then on.

## Details

- A page can still fail with Identify as Chrome on if the page needs a Chrome
  feature that Sval doesn't have.
- A site that checks for bots can ask you to prove you're a person more often
  while Identify as Chrome is on.
- If a site sends you to another site to sign in, turn on Identify as Chrome
  for the sign-in site too.
- Your choice syncs to your other devices.
- On an address like `shop.example.com`, the switch covers that address and
  every address under `shop.example.com`. To cover the whole site, pick the site's name in the menu's title.
- You can't change Identify as Chrome in a private window, because Sval saves
  and syncs the choice.
- The site's page in Settings › Sites has the same switch. A change in
  Settings reloads every open tab on the site.

## Related pages

- [Make a choice for one address on a site](/docs/how-to/privacy/make-a-choice-for-one-address/)
- [Address bar site controls](/docs/reference/privacy-site-controls/)
- [Settings › Sites](/docs/reference/privacy-sites/)
