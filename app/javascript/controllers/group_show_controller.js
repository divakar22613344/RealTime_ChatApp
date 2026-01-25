import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["groupContainer"];

  connect() {
    console.log("Group Show Controller Connected");

    // Listen for turbo:before-stream-render to catch group deletion
    document.addEventListener("turbo:before-stream-render", (event) => {
      const render = event.detail.render;

      // Check if this is the group deletion broadcast
      if (event.detail.formSubmission === undefined) {
        console.log("Stream action:", event.detail);
      }
    });
  }
}
