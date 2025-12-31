 function setTime(temp) {
    const timeDiv = document.querySelector('.time');
    const h1 = timeDiv.querySelector('h1');

    if (temp === 0) {
      timeDiv.style.display = 'none';
    } else {
      timeDiv.style.display = 'block';
      h1.innerHTML = `${temp}<span>s</span>`;
    }
}


window.addEventListener("message", function(event) {
  const { action, data } = event.data;
  if (action === "setTime") {
    setTime(data);
  }
});

