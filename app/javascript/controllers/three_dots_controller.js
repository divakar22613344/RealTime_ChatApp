import { Controller } from "@hotwired/stimulus";

// Connects to data-controller="three_dotts"

import { useClickOutside } from "stimulus-use";

export default class extends Controller {
  static targets = ["dropdownThreeDots"];

  connect() {
    console.log("Hello from three dots controller!");
    useClickOutside(this);
  }

  toggleMenu() {
    this.dropdownThreeDotsTarget.classList.toggle("hidden");
  }

  clickOutside() {
    if (
      this.dropdownThreeDotsTarget &&
      !this.dropdownThreeDotsTarget.classList.contains("hidden")
    )
      this.dropdownThreeDotsTarget.classList.toggle("hidden");
  }
}
