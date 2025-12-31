window.addEventListener("message", function (event) {
  const data = event.data;
  if (data.notify) {
    createNotify(data.mensagem, data.timer);
  }
});

function createNotify(message, duration = 5000) {
  const container = document.getElementById("notify-container");

  const notifyWrapper = document.createElement("div");
  notifyWrapper.classList.add("notify-wrapper");

  const svgIcon = `
    <svg xmlns="http://www.w3.org/2000/svg" width="31" height="29" viewBox="0 0 31 29" fill="none">
      <path d="M14.0742 1.90625C14.9639 1.42574 16.0361 1.42574 16.9258 1.90625L26.3486 6.99609C27.3185 7.51992 27.9238 8.53346 27.9238 9.63574V19.3643C27.9238 20.4665 27.3185 21.4801 26.3486 22.0039L16.9258 27.0938C16.0361 27.5743 14.9639 27.5743 14.0742 27.0938L4.65137 22.0039C3.68151 21.4801 3.07617 20.4665 3.07617 19.3643V9.63574C3.07617 8.53346 3.68151 7.51992 4.65137 6.99609L14.0742 1.90625Z" fill="#B3B3B3" fill-opacity="0.15" stroke="#B3B3B3" stroke-width="2"/>
      <path d="M17.0356 17.0313L18.0313 16.0356L19.5178 17.5291L21.0043 16.0356L22 17.0313L20.5065 18.5178L22 20.0043L21.0043 21L19.5178 19.5065L18.0313 21L17.0356 20.0043L18.5291 18.5178L17.0356 17.0313ZM15.5912 9.40237H19.5178V14.3107C17.9612 14.3107 16.6009 15.1591 15.8716 16.4142H14.6095L14.329 15.0119H10.4024V19.9202H9V8H15.3107L15.5912 9.40237Z" fill="white"/>
    </svg>
  `;

  // Notify content (SVG + message)
  const notify = document.createElement("div");
  notify.classList.add("notify");
  notify.innerHTML = `
    <div class="notify-svg">${svgIcon}</div>
    <span>${message}</span>
  `;

  notifyWrapper.appendChild(notify);
  container.appendChild(notifyWrapper);

  setTimeout(() => {
    notifyWrapper.style.opacity = "0";
    notifyWrapper.style.transition = "opacity 0.5s";
    setTimeout(() => notifyWrapper.remove(), 500);
  }, duration);
}

