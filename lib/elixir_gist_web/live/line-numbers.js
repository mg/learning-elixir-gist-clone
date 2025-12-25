export default {
  mounted() {
    this.el.addEventListener("input", () => {});
  },

  updateLinenumbers() {
    const lineNumberText = document.querySelector("#line-numbers");
    if (!lineNumberText) return;
  },

  updated() {},

  destroyed() {},
};
