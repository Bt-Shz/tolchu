import { Controller } from "@hotwired/stimulus"

const PREVIEW_DEBOUNCE_MS = 300
const DEFAULT_STAGE_MESSAGE = "Drop a video here or choose from your device. MP4, WebM or MOV, up to 100 MB."
const PREVIEW_ERROR_MESSAGE = "Preview unavailable from this link. You can still publish if the file plays in browsers."

export default class extends Controller {
  static targets = [
    "question", "questionCount", "description", "descriptionCount",
    "videoUrl", "freezeAt", "outcomeInput", "outcomeRow", "answerRadio", "addOutcomeButton",
    "stage", "video", "stageMessage", "scrubber", "timeLabel",
    "player", "playButton", "muteButton", "fullscreenButton",
    "testFreezeButton", "announcement", "previewNote",
    "fileInput", "clipSignedId", "fileDetails", "fileName"
  ]

  connect() {
    this.dirty = false
    this.submitting = false
    this.testingFreeze = false
    this.loadedUrl = null
    this.localPreviewUrl = null
    this.urlDebounceTimer = null
    this.frameHandle = null
    this.freezeTestRun = 0
    this.freezeSeekHandler = null
    this.freezeTestArmed = false
    this.freezeTestPoint = null

    this.initializeOutcomes()
    this.syncOutcomes()
    this.updateCounters()
    this.renderPlayback()
    this.renderMute()
    this.renderFullscreen()

    window.addEventListener("beforeunload", this.handleBeforeUnload)
    document.addEventListener("turbo:before-visit", this.handleBeforeVisit)
    document.addEventListener("turbo:before-cache", this.handleBeforeCache)
    document.addEventListener("turbo:submit-end", this.handleSubmitEnd)
    document.addEventListener("fullscreenchange", this.handleFullscreenChange)
    document.addEventListener("webkitfullscreenchange", this.handleFullscreenChange)

    if (this.hasVideoUrlTarget && (this.videoUrlTarget.value.trim() || this.clipSignedIdTarget.value || this.fileInputTarget.files.length)) {
      this.loadPreview()
    }
  }

  disconnect() {
    clearTimeout(this.urlDebounceTimer)
    this.urlDebounceTimer = null
    this.stopFreezeWatch()

    window.removeEventListener("beforeunload", this.handleBeforeUnload)
    document.removeEventListener("turbo:before-visit", this.handleBeforeVisit)
    document.removeEventListener("turbo:before-cache", this.handleBeforeCache)
    document.removeEventListener("turbo:submit-end", this.handleSubmitEnd)
    document.removeEventListener("fullscreenchange", this.handleFullscreenChange)
    document.removeEventListener("webkitfullscreenchange", this.handleFullscreenChange)

    this.teardownVideo()
  }

  markDirty() {
    this.dirty = true
  }

  handleSubmit() {
    this.submitting = true
    this.dirty = false
  }

  handleSubmitEnd = (event) => {
    if (event.target !== this.element) return
    this.submitting = false
    if (!event.detail?.success) this.dirty = true
  }

  handleBeforeUnload = (event) => {
    if (!this.dirty || this.submitting) return
    event.preventDefault()
    event.returnValue = ""
  }

  handleBeforeVisit = (event) => {
    if (!this.dirty || this.submitting) return
    if (!window.confirm("You have unsaved changes. Leave without publishing?")) {
      event.preventDefault()
    }
  }

  handleBeforeCache = () => {
    clearTimeout(this.urlDebounceTimer)
    this.urlDebounceTimer = null
    this.stopFreezeWatch()
    this.teardownVideo()
  }

  initializeOutcomes() {
    const initialized = this.element.dataset.outcomesInitialized === "true"
    let lastVisible = 1
    this.outcomeInputTargets.forEach((input, index) => {
      if (input.value.trim() || this.answerRadioTargets[index]?.checked) lastVisible = Math.max(lastVisible, index)
    })
    this.outcomeRowTargets.forEach((row, index) => {
      row.hidden = index > lastVisible && !(initialized && !row.hidden)
    })
    this.element.dataset.outcomesInitialized = "true"
  }

  syncOutcomes() {
    this.outcomeInputTargets.forEach((input, index) => {
      const radio = this.answerRadioTargets[index]
      if (!radio) return
      radio.setAttribute("aria-label", `Seal Outcome ${index + 1} as answer`)
      radio.disabled = !input.value.trim()
      if (radio.disabled) radio.checked = false
    })
    if (this.hasAddOutcomeButtonTarget) {
      this.addOutcomeButtonTarget.hidden = !this.outcomeRowTargets.some((row) => row.hidden)
    }
  }

  addOutcome() {
    const index = this.outcomeRowTargets.findIndex((row) => row.hidden)
    if (index < 0) return
    this.outcomeRowTargets[index].hidden = false
    this.outcomeInputTargets[index]?.focus()
    this.syncOutcomes()
  }

  updateCounters() {
    if (this.hasQuestionTarget && this.hasQuestionCountTarget) {
      const length = this.questionTarget.value.length
      this.questionCountTarget.textContent = `${length} / 140`
      this.questionCountTarget.classList.toggle("is-near-limit", length >= 120)
    }

    if (this.hasDescriptionTarget && this.hasDescriptionCountTarget) {
      const length = this.descriptionTarget.value.length
      this.descriptionCountTarget.textContent = `${length} / 500`
      this.descriptionCountTarget.classList.toggle("is-near-limit", length >= 450)
    }
  }

  queuePreview() {
    this.fileInputTarget.value = ""
    this.clipSignedIdTarget.value = ""
    this.releaseLocalPreview()
    clearTimeout(this.urlDebounceTimer)
    this.urlDebounceTimer = setTimeout(() => this.loadPreview(), PREVIEW_DEBOUNCE_MS)
  }

  loadPreview() {
    if (!this.hasVideoUrlTarget || !this.hasVideoTarget) return

    const file = this.fileInputTarget.files[0]
    if (file && !this.localPreviewUrl) this.localPreviewUrl = URL.createObjectURL(file)
    const url = this.localPreviewUrl || this.videoUrlTarget.value.trim() || (this.clipSignedIdTarget.value && this.clipSignedIdTarget.dataset.url)
    this.fileDetailsTarget.hidden = !file && !this.clipSignedIdTarget.value
    if (file) this.fileNameTarget.textContent = file.name
    if (!file && !this.isPreviewableUrl(url)) {
      this.resetPreview()
      return
    }

    if (url === this.loadedUrl && this.stageTarget.classList.contains("is-loaded")) return

    this.loadedUrl = url
    this.cancelFreezeTest()
    this.stageTarget.classList.remove("is-loaded", "has-error", "is-frozen")
    this.stageMessageTarget.textContent = "Loading clip preview…"
    this.clearPreviewNote()

    const video = this.videoTarget
    video.playsInline = true
    video.preload = "metadata"
    video.src = url
    video.load()
  }

  chooseFile() {
    this.fileInputTarget.click()
  }

  selectFile() {
    const file = this.fileInputTarget.files[0]
    if (!file) return
    if (file.size > 100 * 1024 * 1024 || !/\.(mp4|webm|mov)$/i.test(file.name)) {
      this.fileInputTarget.value = ""
      this.releaseLocalPreview()
      this.loadPreview()
      this.showPreviewNote("Choose an MP4, WebM or MOV video of 100 MB or smaller.")
      return
    }
    clearTimeout(this.urlDebounceTimer)
    this.releaseLocalPreview()
    this.clipSignedIdTarget.value = ""
    this.videoUrlTarget.value = ""
    this.freezeAtTarget.value = "0"
    this.markDirty()
    this.loadPreview()
  }

  dragOver(event) {
    if (!Array.from(event.dataTransfer.types).includes("Files")) return
    event.preventDefault()
    event.dataTransfer.dropEffect = "copy"
    this.stageTarget.classList.add("is-dragging")
  }

  dragLeave(event) {
    if (!this.stageTarget.contains(event.relatedTarget)) this.stageTarget.classList.remove("is-dragging")
  }

  dropFile(event) {
    event.preventDefault()
    this.stageTarget.classList.remove("is-dragging")
    if (event.dataTransfer.files.length !== 1) {
      this.showPreviewNote("Choose one video at a time.")
      return
    }
    this.fileInputTarget.files = event.dataTransfer.files
    this.selectFile()
  }

  releaseLocalPreview() {
    if (this.localPreviewUrl) URL.revokeObjectURL(this.localPreviewUrl)
    this.localPreviewUrl = null
  }

  onVideoLoadedMetadata() {
    const video = this.videoTarget
    if (!this.loadedUrl || !Number.isFinite(video.duration) || video.duration <= 0) return

    this.stageTarget.classList.add("is-loaded")
    this.stageTarget.classList.remove("has-error", "is-frozen")
    this.clearPreviewNote()

    if (this.hasScrubberTarget) {
      const margin = Math.min(0.1, video.duration / 2)
      this.scrubberTarget.min = String(margin)
      this.scrubberTarget.max = String(video.duration - margin)
      if (this.parsedFreezeAt() > 0) {
        this.freezeAtTarget.value = String(this.clampFreezePoint(this.parsedFreezeAt()))
      }
      this.scrubberTarget.value = String(this.effectiveFreezePoint())
      video.currentTime = this.effectiveFreezePoint()
    }

    this.updateTimeUI()
    this.renderPlayback()
  }

  onVideoLoadedData() {
    this.updateTimeUI()
  }

  onVideoTimeUpdate() {
    const video = this.videoTarget
    if (this.hasScrubberTarget && Number.isFinite(video.duration) && video.duration > 0) {
      this.scrubberTarget.value = String(video.currentTime)
    }
    this.updateTimeUI()

    if (this.freezeTestArmed && !video.seeking) {
      const point = this.freezeTestPoint
      if (point !== null && video.currentTime >= point) {
        this.completeFreezeTest(point)
      }
    }
  }

  onVideoEnded() {
    this.cancelFreezeTest()
    this.renderPlayback()
  }

  onVideoError() {
    if (!this.loadedUrl || !this.videoTarget.getAttribute("src")) return

    this.cancelFreezeTest()
    this.stageTarget.classList.remove("is-loaded", "is-frozen")
    this.stageTarget.classList.add("has-error")
    this.stageMessageTarget.textContent = PREVIEW_ERROR_MESSAGE
    this.showPreviewNote(PREVIEW_ERROR_MESSAGE)
    this.renderPlayback()
  }

  scrub() {
    if (!this.hasVideoTarget || !this.hasScrubberTarget) return
    if (!this.stageTarget.classList.contains("is-loaded")) return
    this.cancelFreezeTest()
    this.videoTarget.pause()
    this.stageTarget.classList.remove("is-frozen")

    const nextTime = Number.parseFloat(this.scrubberTarget.value)
    if (Number.isFinite(nextTime)) {
      const point = this.clampFreezePoint(nextTime)
      this.videoTarget.currentTime = point
      this.scrubberTarget.value = String(point)
      if (this.hasFreezeAtTarget) this.freezeAtTarget.value = String(point)
      this.markDirty()
    }
    this.updateTimeUI()
    this.renderPlayback()
  }

  togglePlay() {
    if (!this.hasVideoTarget || !this.stageTarget.classList.contains("is-loaded")) return

    this.cancelFreezeTest()
    this.stageTarget.classList.remove("is-frozen")

    const video = this.videoTarget
    if (video.paused || video.ended) {
      if (video.ended) video.currentTime = 0
      video.play().catch(() => this.renderPlayback())
    } else {
      video.pause()
      this.saveFreezePoint(this.clampFreezePoint(video.currentTime))
    }
    this.renderPlayback()
  }

  toggleMute() {
    if (!this.hasVideoTarget) return
    this.videoTarget.muted = !this.videoTarget.muted
    this.renderMute()
  }

  testFreeze() {
    if (!this.hasVideoTarget || !this.stageTarget.classList.contains("is-loaded")) return

    const video = this.videoTarget
    if (!Number.isFinite(video.duration) || video.duration <= 0) return
    const point = this.testingFreeze ? this.freezeTestPoint : this.clampFreezePoint(video.currentTime)
    this.cancelFreezeTest()
    const run = this.freezeTestRun
    video.pause()
    this.saveFreezePoint(point)

    this.stageTarget.classList.remove("is-frozen")
    this.testingFreeze = true
    this.freezeTestPoint = point

    // Seeking is asynchronous; frames from before the rewind must not finish this test.
    const start = () => {
      if (run !== this.freezeTestRun || !this.testingFreeze || video.seeking || video.currentTime > 0.05) return
      video.removeEventListener("seeked", start)
      this.freezeSeekHandler = null
      this.freezeTestArmed = true
      this.startFreezeWatch()
      video.play().catch(() => {
        if (run !== this.freezeTestRun) return
        this.cancelFreezeTest()
        this.renderPlayback()
      })
    }
    this.freezeSeekHandler = start
    video.addEventListener("seeked", start)
    video.currentTime = 0
    start()
    this.renderPlayback()
    this.announce(`Testing freeze at ${point.toFixed(1)}s`)
  }

  saveFreezePoint(point) {
    if (this.hasFreezeAtTarget) this.freezeAtTarget.value = String(point)
    this.markDirty()
  }

  cancelFreezeTest() {
    this.freezeTestRun += 1
    this.testingFreeze = false
    this.freezeTestArmed = false
    this.freezeTestPoint = null
    if (this.freezeSeekHandler && this.hasVideoTarget) {
      this.videoTarget.removeEventListener("seeked", this.freezeSeekHandler)
    }
    this.freezeSeekHandler = null
    this.stopFreezeWatch()
  }

  renderPlayback() {
    if (!this.hasPlayButtonTarget || !this.hasVideoTarget) return
    const playing = !this.videoTarget.paused && !this.videoTarget.ended
    this.playButtonTarget.dataset.playing = String(playing)
    this.playButtonTarget.setAttribute("aria-label", playing ? "Pause clip" : "Play clip")
  }

  renderMute() {
    if (!this.hasMuteButtonTarget || !this.hasVideoTarget) return
    const muted = this.videoTarget.muted
    this.muteButtonTarget.setAttribute("aria-pressed", String(!muted))
    this.muteButtonTarget.setAttribute("aria-label", muted ? "Unmute clip" : "Mute clip")
  }

  async toggleFullscreen() {
    if (!this.hasPlayerTarget) return
    const fullscreenElement = document.fullscreenElement || document.webkitFullscreenElement
    try {
      if (fullscreenElement === this.playerTarget) {
        const exit = document.exitFullscreen || document.webkitExitFullscreen
        if (exit) await exit.call(document)
      } else {
        const request = this.playerTarget.requestFullscreen || this.playerTarget.webkitRequestFullscreen
        if (request) await request.call(this.playerTarget)
      }
    } catch {
      this.announce("Fullscreen unavailable. Please try again.")
    }
    this.renderFullscreen()
  }

  handleFullscreenChange = () => {
    this.renderFullscreen()
  }

  renderFullscreen() {
    if (!this.hasPlayerTarget || !this.hasFullscreenButtonTarget) return
    const player = this.playerTarget
    const supported = (player.requestFullscreen && document.fullscreenEnabled !== false) ||
      (player.webkitRequestFullscreen && document.webkitFullscreenEnabled !== false)
    const active = (document.fullscreenElement || document.webkitFullscreenElement) === player
    this.fullscreenButtonTarget.hidden = !supported
    this.fullscreenButtonTarget.setAttribute("aria-label", active ? "Exit fullscreen" : "Enter fullscreen")
    this.fullscreenButtonTarget.setAttribute("aria-pressed", String(active))
  }

  updateTimeUI() {
    if (!this.hasTimeLabelTarget || !this.hasVideoTarget) return
    const current = this.videoTarget.currentTime || 0
    const duration = Number.isFinite(this.videoTarget.duration) ? this.videoTarget.duration : 0
    this.timeLabelTarget.textContent = `${this.formatTime(current)} / ${this.formatTime(duration)}`
  }

  startFreezeWatch() {
    this.stopFreezeWatch()
    const video = this.videoTarget
    if (!video.requestVideoFrameCallback) return
    const run = this.freezeTestRun

    const check = (_now, metadata) => {
      if (run !== this.freezeTestRun || !this.freezeTestArmed) return
      const point = this.freezeTestPoint
      if (!video.seeking && metadata.mediaTime >= point && video.currentTime >= point) {
        this.completeFreezeTest(point)
        return
      }
      this.frameHandle = video.requestVideoFrameCallback(check)
    }

    this.frameHandle = video.requestVideoFrameCallback(check)
  }

  stopFreezeWatch() {
    if (this.frameHandle && this.hasVideoTarget && this.videoTarget.cancelVideoFrameCallback) {
      this.videoTarget.cancelVideoFrameCallback(this.frameHandle)
    }
    this.frameHandle = null
  }

  completeFreezeTest(point) {
    if (!this.testingFreeze) return
    this.cancelFreezeTest()

    const video = this.videoTarget
    video.pause()
    video.currentTime = point
    if (this.hasScrubberTarget) {
      this.scrubberTarget.value = String(point)
    }
    this.stageTarget.classList.add("is-frozen")
    this.updateTimeUI()
    this.renderPlayback()
    this.announce(`Froze at ${point.toFixed(1)}s`)
  }

  effectiveFreezePoint() {
    const duration = this.videoTarget.duration
    if (!Number.isFinite(duration) || duration <= 0) return null
    const freezeAt = this.parsedFreezeAt()
    return freezeAt > 0 && freezeAt < duration ? freezeAt : duration / 2
  }

  clampFreezePoint(time) {
    const duration = this.videoTarget.duration
    const margin = Math.min(0.1, duration / 2)
    return Math.min(duration - margin, Math.max(margin, Math.round(time * 100) / 100))
  }

  parsedFreezeAt() {
    if (!this.hasFreezeAtTarget) return 0
    const value = Number.parseFloat(this.freezeAtTarget.value)
    return Number.isFinite(value) && value > 0 ? value : 0
  }

  isPreviewableUrl(url) {
    if (!url) return false
    if (url.startsWith("https://")) return true
    return url.startsWith("/") && !url.startsWith("//") && !url.startsWith("/\\")
  }

  resetPreview() {
    this.teardownVideo()
    if (this.hasStageTarget) {
      this.stageTarget.classList.remove("is-loaded", "has-error", "is-frozen")
    }
    if (this.hasStageMessageTarget) {
      this.stageMessageTarget.textContent = DEFAULT_STAGE_MESSAGE
    }
    this.clearPreviewNote()
    this.announce("")
  }

  teardownVideo() {
    this.loadedUrl = null
    this.releaseLocalPreview()
    this.cancelFreezeTest()
    if (!this.hasVideoTarget) return

    const video = this.videoTarget
    video.pause()
    video.removeAttribute("src")
    video.load()
    if (this.hasScrubberTarget) {
      this.scrubberTarget.max = "0"
      this.scrubberTarget.value = "0"
    }
    this.updateTimeUI()
    this.renderPlayback()
  }

  showPreviewNote(message) {
    if (!this.hasPreviewNoteTarget) return
    this.previewNoteTarget.textContent = message
    this.previewNoteTarget.hidden = false
  }

  clearPreviewNote() {
    if (!this.hasPreviewNoteTarget) return
    this.previewNoteTarget.textContent = ""
    this.previewNoteTarget.hidden = true
  }

  announce(message) {
    if (!this.hasAnnouncementTarget) return
    this.announcementTarget.textContent = message
  }

  formatTime(seconds) {
    if (!Number.isFinite(seconds) || seconds < 0) return "0:00.0"
    const mins = Math.floor(seconds / 60)
    const secs = (seconds % 60).toFixed(1).padStart(4, "0")
    return `${mins}:${secs}`
  }
}
