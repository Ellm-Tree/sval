# Reader View for the phone apps

What the iPhone and Android apps share to show an article on its own.

- `readability/`: Mozilla's Readability 0.6.0, as Firefox ESR carries it in
  `toolkit/components/reader/readability`. Copy the files again when the ESR
  base moves to a newer one, and never edit them here.
- `reader.js`: `canRead`, which says whether a page looks like an article, and
  `readArticle`, which returns its text as markup made only of the elements
  and attributes the file lists.
- `reader.css`: the article's look. The app puts `data-theme`, `data-font`
  and `--scale` on the root element.

The app shows the markup in a web view that runs no scripts, under the
content security policy in `mobile/ios/Sval/PageReader.swift`.
