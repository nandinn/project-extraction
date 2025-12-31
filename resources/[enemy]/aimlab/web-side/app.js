const ui_events = {}

ui_events.show = function(data) {
  $('#ingameScreen').fadeIn(200)
  $('body').fadeIn(500)
}

ui_events.close = function() {
  $('#ingameScreen').fadeOut(200)
  $('body').fadeOut(500)
  window.location.reload();
}

ui_events.training = function(data) {
  if (data.toggle) {
    $('#iniciar').html('<b>E</b> PAUSAR')
  } else {
    $('#iniciar').html('<b class="dark">E</b> INICIAR')
  }
}

ui_events.rolls = function(data) {
  if (data.toggle) {
    $('#rolls').html('<b>Y</b> ROLAMENTO')
  } else {
    $('#rolls').html('<b class="dark">Y</b> ROLAMENTO')
  }
}

ui_events.movements = function(data) {
  if (data.toggle) {
    $('#movements').html('<b>U</b> MOVIMENTO')
  } else {
    $('#movements').html('<b class="dark">U</b> MOVIMENTO')
  }
}

ui_events.targets = function(data) {
  $('#targets').html(`<i class="fa-solid fa-location-crosshairs"></i> ${data.kills}<span>/${data.targets}</span>`)
}

$(document).ready(function () {
  window.addEventListener("message", function (event) {
    // console.log('[AIMLAB MODULE] NUI EVENT CALLED: ', JSON.stringify(event.data))
    if (ui_events[event.data.action]) {
      ui_events[event.data.action](event.data)
    }
  })

  document.onkeyup = data => {
		if (data["key"] === "Escape") {
      ui_events.close()
      $.post('http://aimlab/closeNui')
		}
	};
});
