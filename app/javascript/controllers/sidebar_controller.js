import { Controller } from "@hotwired/stimulus";

// Connects to data-controller="sidebar"
export default class extends Controller {
  static targets = ["sidebar"];

  connect() {
    console.log("Hello from sidebar!");
    this.initializeSidebarState();
  }

  initializeSidebarState() {
    this.sidebarDiv = document.getElementById("sidebar_div");
    this.sidebarContent = document.getElementById("sidebar_content");
    this.iconSidebar = document.getElementById("sidebar_button_slide");

    // Apply transition to sidebar div
    if (this.sidebarDiv) {
      this.sidebarDiv.style.transition = "width 0.3s ease-in-out";
    }

    // Get the stored sidebar position from localStorage or default to 'open'
    let storedPosition = localStorage.getItem("sidebar_position");

    // If storedPosition is null (no preference saved), default to "open"
    if (storedPosition === null) {
      storedPosition = "open";
      localStorage.setItem("sidebar_position", storedPosition);
    }
    if (storedPosition === "open") {
      this.openSidebarUI();
    } else {
      this.closeSidebarUI();
    }
  }

  toggle(e) {
    e.preventDefault();

    let storedPosition = localStorage.getItem("sidebar_position");

    if (storedPosition === "open") {
      this.closeSidebarUI();
      localStorage.setItem("sidebar_position", "closed");
    } else {
      this.openSidebarUI();
      localStorage.setItem("sidebar_position", "open");
    }

    console.log(
      "Sidebar position stored:",
      localStorage.getItem("sidebar_position"),
    );
  }

  openSidebarUI() {
    console.log("Opening sidebar");

    // Change angle to right arrow
    if (this.iconSidebar) {
      this.iconSidebar.innerHTML = `<path fill="currentColor" d="M64 448c-8.188 0-16.38-3.125-22.62-9.375c-12.5-12.5-12.5-32.75 0-45.25L178.8 256L41.38 118.6c-12.5-12.5-12.5-32.75 0-45.25s32.75-12.5 45.25 0l160 160c12.5 12.5 12.5 32.75 0 45.25l-160 160C80.38 444.9 72.19 448 64 448z"></path>`;
    }

    // Set width to 25% (opens sidebar)
    if (this.sidebarDiv) {
      this.sidebarDiv.setAttribute(
        "style",
        "width: 25% !important; min-width: 25% !important; transition: width 0.3s ease-in-out !important;",
      );
      this.sidebarDiv.classList.remove("sidebar_div_close");
    }

    if (this.sidebarContent) {
      this.sidebarContent.classList.remove("slidebar_close");
      this.sidebarContent.classList.add("slidebar_open");
    }
  }

  closeSidebarUI() {
    console.log("Closing sidebar");

    // Change to the left arrow
    if (this.iconSidebar) {
      this.iconSidebar.innerHTML = `<path fill="currentColor" d="M192 448c-8.188 0-16.38-3.125-22.62-9.375l-160-160c-12.5-12.5-12.5-32.75 0-45.25l160-160c12.5-12.5 32.75-12.5 45.25 0s12.5 32.75 0 45.25L77.25 256l137.4 137.4c12.5 12.5 12.5 32.75 0 45.25C208.4 444.9 200.2 448 192 448z"></path>`;
    }

    // Set width to 60px (closes sidebar) with !important
    if (this.sidebarDiv) {
      this.sidebarDiv.setAttribute(
        "style",
        "width: 60px !important; min-width: 60px !important; overflow: visible !important; transition: width 0.3s ease-in-out !important;",
      );
      this.sidebarDiv.classList.add("sidebar_div_close");
    }

    if (this.sidebarContent) {
      this.sidebarContent.classList.remove("slidebar_open");
      this.sidebarContent.classList.add("slidebar_close");
    }
  }
}
