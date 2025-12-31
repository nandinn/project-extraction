var maxCheckpoint = 0;
var Checkpoint = 0;

$(document).ready(function(){

	window.addEventListener("message",function(event){

		if (event["data"]["show"] !== undefined){
			if (event["data"]["show"] == true){
				$("#displayRunners").css("display","block");
				maxCheckpoint = event["data"]["maxCheckpoint"];
				Checkpoint = 1;
			} else {
				$("#displayRunners").css("display","none");
			}
			return
		}

		if (event["data"]["upCheckpoint"] !== undefined){
			Checkpoint = Checkpoint + 1;
			return
		}

		if (event["data"]["ranking"] !== undefined){
			$(".container").css("display","none");
			$("#displayRunners").css("display","none");
			if (event["data"]["ranking"] == false){
				$(".container").css("display","none");
				$("#displayRanking").css("display","none");
			} else {

				var resultTable = event["data"]["ranking"];

				if (resultTable !== "[]"){
					$(".container").css("display","block");
					$("#displayRanking").css("display","block");
					
					var position = 0;
					$("#displayRanking").html("");
					$("#displayRanking").html(`
						<header>
							<i class="fa-solid fa-flag-checkered"></i>
							<div class="h_text">
								<h3>PRESSIONE <span>F1</span> PARA FECHAR</h3>
								<p>RANKING DA CORRIDA</p>
							</div>
						</header>
						<div id="raceTitle">Olá, <span>${event["data"]["username"]}</span>!</div>
						<div id="raceLegend">Lista dos 5 melhores desta corrida.</div>
					`);

					$("#displayRanking").css("display","block");

					$.each(JSON.parse(resultTable),(k,v) => {
						$('#displayRanking').append(`
							<div id="raceLine">
								<div class="racePosition">${position = position + 1}</div>
								<div class="raceName">${v["name"]} [${v["user_id"]}]</div>
								<div class="raceVehicle">${v["vehicle"]}</div>
								<div class="racePoints">${converTime(parseInt(v["points"] / 1000))} </div>
							</div>
						`);
					});
				}
			}
			return
		}

		$("#displayRunners").html(`
			<span>CHECKPOINT</span><br> <s>${Checkpoint}/${maxCheckpoint}</s><br>
			<span>TEMPO</span><br> <s>${converTime(parseInt(event["data"]["Points"] / 1000))}</s>
		`);

		if (parseInt(event["data"]["Explosive"]) > 0){
			$('#displayRunners').append(`<br><span>EXPLOSÃO</span><br> <s>${converTime(parseInt(event["data"]["Explosive"] / 1000))}</s>`);
		}
	});

	document.onkeyup = data => {
		if (data["key"] === "Escape") {
			$(".container").css("display", "none")
			$("#displayRanking").css("display","none");
		}
	};
});


const formatarNumero = (n) => {
	var n = n.toString();
	var r = '';
	var x = 0;

	for (var i = n.length; i > 0; i--) {
		r += n.substr(i - 1, 1) + (x == 2 && i != 1 ? '.' : '');
		x = x == 2 ? 0 : x + 1;
	}

	return r.split('').reverse().join('');
}

const converTime = (n) => {
	let hours   = Math.floor(n / 3600);
	let minutes = Math.floor((n - (hours * 3600)) / 60);
	let seconds = n - (hours * 3600) - (minutes * 60);

	hours < 10 ? hours = `0${hours}` : hours
	minutes < 10 ? minutes = `0${minutes}` : minutes
	seconds < 10 ? seconds = `0${seconds}` : seconds

	return `${hours}:${minutes}:${seconds}`
}



