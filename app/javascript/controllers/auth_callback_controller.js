import { Controller } from "@hotwired/stimulus"

// Reads the Supabase token from the URL fragment and posts it to the server.
export default class extends Controller {
  static targets = ["form", "token", "type", "message"]

  connect() {
    const params = new URLSearchParams(window.location.hash.slice(1))
    history.replaceState(null, "", window.location.pathname)

    if (params.get("error")) {
      this.messageTarget.textContent = params.get("error_description") || "Não foi possível entrar."
    } else if (params.get("access_token")) {
      this.tokenTarget.value = params.get("access_token")
      this.typeTarget.value = params.get("type") || ""
      this.formTarget.requestSubmit()
    } else {
      this.messageTarget.textContent = "O link expirou ou já foi usado. Peça um novo."
    }
  }
}
