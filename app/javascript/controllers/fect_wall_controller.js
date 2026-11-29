import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["screen", "controls", "position"]

  connect() {
    this.slides = Array.from(this.screenTarget.children)
    this.index = 0
    this.motionPreference = window.matchMedia("(prefers-reduced-motion: reduce)")
    this.updateMotionPreference = this.updateMotionPreference.bind(this)
    this.motionPreference.addEventListener("change", this.updateMotionPreference)

    this.screenTarget.classList.add("is-carousel")
    this.slides.forEach((slide, index) => this.setCurrent(slide, index === 0))
    this.controlsTarget.hidden = false
    this.updateMotionPreference()
    this.timer = window.setInterval(() => this.advance(), 3000)
  }

  disconnect() {
    window.clearInterval(this.timer)
    this.motionPreference.removeEventListener("change", this.updateMotionPreference)
    this.finishTransition()
    this.screenTarget.classList.remove("is-carousel")
    this.slides.forEach(slide => {
      this.setCurrent(slide, false)
      slide.inert = false
    })
    this.controlsTarget.hidden = true
  }

  previous() {
    this.show(-1)
  }

  next() {
    this.show(1)
  }

  updateMotionPreference() {
    if (this.motionPreference.matches) this.finishTransition()
  }

  advance() {
    if (this.motionPreference.matches || document.hidden ||
        this.screenTarget.contains(document.activeElement)) return

    this.show(1)
  }

  show(direction) {
    this.finishTransition()
    const outgoing = this.slides[this.index]
    this.index = (this.index + direction + this.slides.length) % this.slides.length
    const incoming = this.slides[this.index]
    this.positionTarget.textContent = `${this.index + 1} / ${this.slides.length}`
    this.setCurrent(outgoing, false)
    this.setCurrent(incoming, true)
    if (this.motionPreference.matches) return

    outgoing.classList.add("is-leaving")
    const options = { duration: 280, easing: "ease-in-out" }
    const exit = outgoing.animate([{ transform: "translateY(0)" }, { transform: `translateY(${-direction * 100}%)` }], options)
    const enter = incoming.animate([{ transform: `translateY(${direction * 100}%)` }, { transform: "translateY(0)" }], options)
    this.transition = { outgoing, exit, enter }
    exit.onfinish = () => this.finishTransition()
  }

  finishTransition() {
    if (!this.transition) return

    const { outgoing, exit, enter } = this.transition
    this.transition = null
    exit.onfinish = null
    exit.cancel()
    enter.cancel()
    outgoing.classList.remove("is-leaving")
  }

  setCurrent(slide, current) {
    slide.classList.toggle("is-current", current)
    slide.inert = !current
  }
}
