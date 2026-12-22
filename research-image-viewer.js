const viewer = document.querySelector(".research-image-viewer");
const preview = viewer.querySelector("img");

for (const link of document.querySelectorAll(".research-figure > a:has(.research-pipeline-image)")) {
  link.addEventListener("click", (event) => {
    if (event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) return;
    event.preventDefault();
    preview.src = link.href;
    preview.alt = link.querySelector("img").alt;
    viewer.showModal();
  });
}
