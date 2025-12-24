const plugin = require("tailwindcss/plugin");
const fs = require("fs");
const path = require("path");

module.exports = plugin(function ({ addUtilities }) {
  // Read the chevron-right icon SVG
  let iconsDir = path.join(__dirname, "../../deps/heroicons/optimized");
  let iconPath = path.join(iconsDir, "/24/outline/chevron-right.svg");
  let content = fs
    .readFileSync(iconPath)
    .toString()
    .replace(/\r?\n|\r/g, "");
  content = encodeURIComponent(content);

  const utilities = {
    ".link-big": {
      display: "inline-flex",
      "align-items": "center",
      "&::before": {
        content: '""',
        "--hero-chevron": `url('data:image/svg+xml;utf8,${content}')`,
        "-webkit-mask": "var(--hero-chevron)",
        mask: "var(--hero-chevron)",
        "mask-repeat": "no-repeat",
        "background-color": "currentColor",
        display: "inline-block",
        width: "1rem",
        height: "1rem",
      },
    },
  };

  addUtilities(utilities);
});
