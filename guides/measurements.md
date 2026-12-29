# Measurements

- **Bytes** count the UTF-8 encoding. `é` takes two bytes.
- **Code points** count Unicode scalars. A combining mark is a separate code point.
- **Words** count runs of non-whitespace characters. Runs of Unicode whitespace
  separate words.

Try `textsize inspect stats 'café 🩸'` for an example with all three counts.
