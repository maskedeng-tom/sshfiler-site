// "Copy" buttons on the sample code blocks.
document.querySelectorAll(".code-copy").forEach((button) => {
  const label = button.textContent;
  button.addEventListener("click", async () => {
    const code = button.closest(".code-block").querySelector("code").textContent;
    try {
      await navigator.clipboard.writeText(code);
    } catch {
      const range = document.createRange();
      range.selectNodeContents(button.closest(".code-block").querySelector("code"));
      const sel = getSelection();
      sel.removeAllRanges();
      sel.addRange(range);
      document.execCommand("copy");
      sel.removeAllRanges();
    }
    button.textContent = button.dataset.done;
    setTimeout(() => { button.textContent = label; }, 1600);
  });
});
