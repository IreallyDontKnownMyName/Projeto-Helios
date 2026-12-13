extends RefCounted
## Perguntas de cenário para o ensino médio. Cada resposta recebe uma explicação.

const BRIEFINGS := {
	"forecast": ["OBSERVATÓRIO", [
		["O satélite registrou um clarão e uma nuvem de plasma. Qual é a diferença?",
			["São dois nomes para a mesma coisa", "O clarão é radiação. A nuvem carrega matéria e campo magnético", "A nuvem é fumaça da atmosfera terrestre"], 1,
			"Uma erupção solar pode liberar um pulso de radiação. Uma ejeção de massa coronal lança plasma e campo magnético. Os dois eventos podem ocorrer juntos."],
		["A nuvem viaja em direção à Terra. Qual aviso faz sentido agora?",
			["Toda a cidade ficará sem energia", "O Sol vai parar de brilhar", "Há risco. Vamos acompanhar as medições e preparar a rede"], 2,
			"A trajetória e a interação com o campo magnético terrestre influenciam o risco. Um alerta mobiliza equipes mesmo sem certeza de apagão."],
		["Por que a equipe monitora os transformadores durante a tempestade?",
			["Variações no campo magnético podem induzir correntes nas linhas", "Os cabos deixam de receber luz solar", "O calor do Sol chega pela tomada"], 0,
			"Variações do campo magnético podem induzir correntes extras na rede. Em eventos fortes, elas podem aquecer transformadores e comprometer a operação."],
	]],
	"broadcast": ["CENTRAL DE COMUNICAÇÕES", [
		["Uma mensagem viral diz que o Sol vai apagar. O que você envia ao bairro?",
			["Repasso a mensagem para garantir", "Verifico a fonte e publico o risco e as orientações oficiais", "Prometo que nada vai acontecer"], 1,
			"Um alerta útil informa o que se sabe, o que ainda é incerto e o que fazer. O Sol continua brilhando durante uma tempestade solar."],
		["A internet fica instável. Qual plano alcança mais moradores?",
			["Publicar só nas redes sociais", "Esperar todos os celulares voltarem", "Combinar rádio, pontos de informação e equipes locais"], 2,
			"Usar canais diferentes reduz a dependência de um único serviço. Avisos precisam alcançar também quem está sem celular ou conexão."],
		["O GPS está impreciso e alguns rádios têm interferência. Isso prova que houve apagão elétrico?",
			["Não. São efeitos distintos e a rede elétrica pode continuar funcionando", "Sim. Tecnologia funciona ou cai toda de uma vez", "Sim. O Sol desligou todos os satélites"], 0,
			"Clima espacial pode afetar navegação e certos sinais de rádio mesmo sem derrubar a eletricidade da cidade."],
	]],
	"safety": ["ESCOLA · SIMULADO DE EMERGÊNCIA", [
		["Ao voltar da escola, você vê um cabo no chão, sem faíscas. O que faz?",
			["Passo por cima rapidamente", "Tento puxar o cabo com um objeto", "Mantenho distância, aviso um adulto e acionamos o serviço responsável"], 2,
			"Um cabo caído pode estar energizado mesmo sem faíscas. Não se aproxime. A concessionária ou as equipes de emergência devem controlar o local."],
		["A queda de energia interrompe a aula e o celular está quase sem bateria.",
			["Fico com a turma e sigo o plano da escola", "Saio sozinho para procurar sinal", "Uso a lanterna do celular até acabar a bateria"], 0,
			"Siga o plano da escola e as orientações dos responsáveis. Lanternas a pilha e contatos anotados ajudam quando a bateria ou a rede falham."],
		["Em casa, a energia caiu e há alimentos na geladeira. Qual é o primeiro passo?",
			["Abrir a porta a cada poucos minutos", "Deixar a porta fechada e seguir as orientações oficiais sobre os alimentos", "Experimentar a comida para ver se ficou boa"], 1,
			"Manter a geladeira fechada ajuda a conservar o frio. Cheiro e sabor não garantem que um alimento esteja seguro."],
	]],
	"grid": ["SUBESTAÇÃO · PLANO DE CONTINUIDADE", [
		["Há energia de reserva para três instalações. Qual conjunto protege funções essenciais?",
			["Hospital, água e comunicação de emergência", "Hospital, shopping e letreiro", "Letreiro, shopping e iluminação decorativa"], 0,
			"Esses três serviços mantêm atendimento, abastecimento e coordenação. A escolha protege pessoas que têm menos alternativas durante a crise."],
		["A cidade tem painéis solares. Eles vão manter o hospital ligado se a rede cair?",
			["Sim. Basta o Sol nascer", "Só se o sistema estiver preparado para alimentar as cargas sem depender da rede", "Sim. É só conectar qualquer bateria"], 1,
			"Uma instalação comum pode desligar quando a rede cai. Operar separadamente exige projeto, controles e fontes de reserva adequados."],
		["A energia voltou na praça, mas a bomba de um bairro segue parada. Qual é a decisão?",
			["Encerrar o atendimento imediatamente", "Pedir que moradores consertem a bomba", "Manter a resposta e verificar os bairros e serviços ainda afetados"], 2,
			"A recuperação acontece em etapas. As equipes verificam equipamentos e mantêm o apoio a quem continua sem atendimento."],
	]],
}
