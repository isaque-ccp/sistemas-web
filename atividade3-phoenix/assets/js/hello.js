
// INF321 - Unidade 4.1 | Comportamento da página /hello (slide 52)
// Acrescentado ao final de assets/js/app.js pelo aplicar.sh.
// O if evita erro nas páginas que não têm o elemento #mensagem.
document.addEventListener("DOMContentLoaded", () => {
  const mensagem = document.querySelector("#mensagem")
  if (mensagem) {
    mensagem.textContent = "Mensagem alterada pelo JavaScript!"
  }
})
