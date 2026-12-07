"use strict";

document.documentElement.classList.add("js");

const screenshotCatalog = {
  home: {
    title: "Home",
    alt: "Klyriva Home screen with document shortcuts and recent files",
    caption: "Home screen with recent documents and quick actions.",
    src: "assets/screenshots/processed/home/home.jpg",
  },
  "pdf-viewer": {
    title: "PDF Viewer",
    alt: "Klyriva PDF reader showing a document and viewer controls",
    caption: "PDF reader with document controls and page navigation.",
    src: "assets/screenshots/processed/pdf-viewer/pdf-viewer.jpg",
  },
  "circle-search": {
    title: "Circle & Search",
    alt: "Klyriva Circle & Search action sheet for a selected PDF region",
    caption: "Available search, text, image, copy, and share actions for a selected region.",
    src: "assets/screenshots/processed/circle-search/circle-search-actions.jpg",
  },
  ocr: {
    title: "OCR",
    alt: "Klyriva region-selection screen shown before OCR recognition",
    caption: "Region-selection step before OCR; this capture does not show recognized text.",
    src: "assets/screenshots/processed/ocr/ocr-region-selection.jpg",
  },
  "document-chat": {
    title: "Document Chat",
    alt: "Klyriva Document Chat results with relevant passages and a summary excerpt",
    caption: "Document research results with relevant passages and an extractive summary.",
    src: "assets/screenshots/processed/document-chat/document-chat.jpg",
  },
  "document-editing": {
    title: "Document Editing",
    alt: "Klyriva PDF editor with page thumbnails and annotation controls",
    caption: "PDF editor with page thumbnails and annotation controls.",
    src: "assets/screenshots/processed/document-editing/document-editing.jpg",
  },
  "file-tools": {
    title: "File Tools",
    alt: "Klyriva PDF viewer quick-actions menu with file operations",
    caption: "PDF viewer quick-actions menu; this is not the full File Tools screen.",
    src: "assets/screenshots/processed/file-tools/pdf-quick-actions.jpg",
  },
};

function updateCaptureStatus() {
  const status = document.querySelector("#capture-status-text");
  if (!status) return;

  const available = Object.values(screenshotCatalog).filter(
    (screenshot) => screenshot.src,
  ).length;
  status.textContent = `${available} of ${Object.keys(screenshotCatalog).length} screenshots captured`;
}

function setupNavigation() {
  const toggle = document.querySelector(".nav-toggle");
  const navigation = document.querySelector("#primary-navigation");
  if (!toggle || !navigation) return;

  const closeMenu = () => {
    toggle.setAttribute("aria-expanded", "false");
    toggle.setAttribute("aria-label", "Open navigation");
    navigation.classList.remove("is-open");
  };

  toggle.addEventListener("click", () => {
    const isOpen = toggle.getAttribute("aria-expanded") === "true";
    toggle.setAttribute("aria-expanded", String(!isOpen));
    toggle.setAttribute(
      "aria-label",
      isOpen ? "Open navigation" : "Close navigation",
    );
    navigation.classList.toggle("is-open", !isOpen);
  });

  navigation.querySelectorAll("a").forEach((link) => {
    link.addEventListener("click", closeMenu);
  });

  document.addEventListener("keydown", (event) => {
    if (event.key === "Escape") closeMenu();
  });

  window.addEventListener("resize", () => {
    if (window.innerWidth > 800) closeMenu();
  });
}

function setupRevealAnimations() {
  const targets = document.querySelectorAll("[data-reveal]");
  const reducedMotion = window.matchMedia(
    "(prefers-reduced-motion: reduce)",
  ).matches;

  if (reducedMotion || !("IntersectionObserver" in window)) {
    targets.forEach((target) => target.classList.add("is-visible"));
    return;
  }

  const observer = new IntersectionObserver(
    (entries, currentObserver) => {
      entries.forEach((entry) => {
        if (!entry.isIntersecting) return;
        entry.target.classList.add("is-visible");
        currentObserver.unobserve(entry.target);
      });
    },
    { threshold: 0.12, rootMargin: "0px 0px -36px 0px" },
  );

  targets.forEach((target) => observer.observe(target));
}

function setupScreenshotGallery() {
  const dialog = document.querySelector("#screenshot-dialog");
  const content = document.querySelector("#preview-content");
  const title = document.querySelector("#preview-title");
  const caption = document.querySelector("#preview-caption");
  const closeButton = document.querySelector(".preview-close");
  if (!dialog || !content || !title || !caption || !closeButton) return;

  document.querySelectorAll("[data-preview-key]").forEach((button) => {
    button.addEventListener("click", () => {
      const screenshot = screenshotCatalog[button.dataset.previewKey];
      if (!screenshot || !screenshot.src) return;

      title.textContent = screenshot.title;
      caption.textContent = screenshot.caption;
      content.replaceChildren();

      const image = document.createElement("img");
      image.src = screenshot.src;
      image.alt = screenshot.alt;
      image.decoding = "async";
      content.append(image);

      if (typeof dialog.showModal === "function") dialog.showModal();
    });
  });

  closeButton.addEventListener("click", () => dialog.close());
  dialog.addEventListener("keydown", (event) => {
    if (event.key !== "Escape") return;
    event.preventDefault();
    dialog.close();
  });
  dialog.addEventListener("click", (event) => {
    if (event.target === dialog) dialog.close();
  });
}

function setCurrentYear() {
  const year = document.querySelector("#current-year");
  if (year) year.textContent = String(new Date().getFullYear());
}

updateCaptureStatus();
setupNavigation();
setupRevealAnimations();
setupScreenshotGallery();
setCurrentYear();
