import { Controller } from "@hotwired/stimulus";

// Connects to data-controller="turbomodal"
export default class extends Controller {
  connect() {
    console.log("TurboModal Controller Connected");
    this.showModal();
  }

  showModal() {
    // Get the modal and overlay elements
    const modal = this.element.querySelector(".modal");
    const overlay = this.element.querySelector(".blur-overlay");

    if (modal && overlay) {
      // Make them visible
      modal.style.display = "block";
      overlay.style.display = "block";

      // Position modal in center using JavaScript
      modal.style.position = "fixed";
      modal.style.top = "50%";
      modal.style.left = "50%";
      modal.style.transform = "translate(-50%, -50%)";
      modal.style.zIndex = "10000";
      modal.style.width = "90%";
      modal.style.maxWidth = "600px";
      modal.style.maxHeight = "90vh";
      modal.style.backgroundColor = "white";
      modal.style.borderRadius = "8px";
      modal.style.padding = "2rem";
      modal.style.boxShadow = "0 4px 20px rgba(0, 0, 0, 0.15)";
      modal.style.overflow = "auto";

      // Position overlay
      overlay.style.display = "block";
      overlay.style.position = "fixed";
      overlay.style.top = "0";
      overlay.style.left = "0";
      overlay.style.width = "100%";
      overlay.style.height = "100%";
      overlay.style.backgroundColor = "rgba(0, 0, 0, 0.7)";
      overlay.style.zIndex = "9998";
    }
  }

  close() {
    console.log("Closing modal");
    // Clear the turbo frame by navigating away or refreshing
    const frame = document.querySelector("turbo-frame#modal");
    if (frame) {
      frame.innerHTML = "";
    }
  }

  submitEnd(event) {
    console.log("Form submitted");
    // Close modal after successful submission
    if (event.detail.formSubmission.result.success) {
      this.close();
    }
  }
}
