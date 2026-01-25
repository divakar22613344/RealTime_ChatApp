import { Controller } from "@hotwired/stimulus";

// Connects to data-controller="slide"
export default class extends Controller {
  static targets = ["section"];

  connect() {
    console.log("Slide controller connected");
    this.currentSlideIndex = 0; // Keep track of the current slide
    this.updateVisibility(); // Initialize visibility
    console.log("this.currentSlideIndex=", this.currentSlideIndex);
  }

  // Move to the next slide
  next() {
    console.log("clicked!");
    console.log("this.currentSlideIndex=", this.currentSlideIndex);
    console.log("this.targets.length - 1 =", this.sectionTargets.length - 1);

    if (this.currentSlideIndex < this.sectionTargets.length - 1) {
      this.currentSlideIndex += 1;
      this.updateVisibility();
    }
  }

  // Move to the previous slide
  prev() {
    if (this.currentSlideIndex > 0) {
      this.currentSlideIndex -= 1;
      this.updateVisibility();
    }
  }

  // Update the visibility of slides
  updateVisibility() {
    this.sectionTargets.forEach((section, index) => {
      section.classList.toggle(
        "translate-x-0",
        index === this.currentSlideIndex,
      );
      section.classList.toggle(
        "-translate-x-full",
        index !== this.currentSlideIndex && index < this.currentSlideIndex,
      );
      section.classList.toggle(
        "translate-x-full",
        index !== this.currentSlideIndex && index > this.currentSlideIndex,
      );
    });
  }
}
