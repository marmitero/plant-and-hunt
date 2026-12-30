extends RefCounted
const ACT = [
 "I • Uma casa com dois endereços",
 "II • Dois sacos com o mesmo rasgo",
 "III • A ceia de quem não voltou",
 "IV • O livro que secou aberto",
 "V • A casa que anda",
 "VI • A greve dos relógios",
 "VII • O ensaio da enchente",
 "VIII • O preço da enchente"
]
const Q = [
 [
  "A assinatura",
  "compra",
  "Benta pede que confira o número. A segunda chave tem o mesmo número de sua casa, seguido de uma letra B. Assinar abre a fazenda e assegura o direito de passagem."
 ],
 [
  "O gosto do chão",
  "produção",
  "A primeira cesta deixa cristais de sal no balcão. Nilo os reconhece de um naufrágio que ocorreu muito longe do mar. Uma amostra do Lume ou uma primeira venda também revela os cristais."
 ],
 [
  "Uma dúzia a menos",
  "conversa",
  "Mina devolve os ovos da fotografia, agora ocos. Dentro há recibos enrolados. Ela quer recibo de entrega, pois já perdeu a casa uma vez no papel."
 ],
 [
  "A escada",
  "serviço",
  "Sustente uma rota de abastecimento e escolha onde montar a passagem. O acesso pela horta incomoda a produção. Pelo mercado, a rua só pode subir durante o expediente."
 ],
 [
  "O dia do fiado",
  "conversa",
  "Dora, da Casa Fio, dá sementes a prazo. Gaspar, do Depósito Barlavento, cobre a oferta e espalha que o fiado de Dora termina em trabalho de graça. Há duas listas de devedores, com caligrafia idêntica."
 ],
 [
  "A troca de placas",
  "produção",
  "Um ajudante gira as placas e o caminhão de gelo descarrega na praça. Ajude a servir comida, venda a carga ou recupere a peça do freio. A ferramenta traz o selo da Rua Baixa."
 ],
 [
  "Peso morto",
  "serviço",
  "Faça uma balança circular entre três bancas. Os sacos têm o mesmo peso. A diferença é uma taxa que só aparece no verso da etiqueta do atacado."
 ],
 [
  "Uma linha no jornal",
  "vida",
  "Zeca encontra a chapa do seu anúncio sob a mesa de impressão. A frase “imóvel sujeito a inundação” foi retirada para caber um cupom. Decida se o nome do tipógrafo sai na errata."
 ],
 [
  "Mesa para treze",
  "produção",
  "No inverno se põe uma cadeira vazia para Aída. Uma décima terceira marmita volta quente do porão. A pessoa que a recebeu se recusa a comer de favor."
 ],
 [
  "Um nome no avental",
  "conversa",
  "Íris reconhece a costura de sua mãe, barqueira dada como morta. Mina explica que a mulher passou os últimos anos ensinando crianças de baixo a ler o nível da água."
 ],
 [
  "O que o sino custa",
  "serviço",
  "Consiga metal, refeições ou frete para um novo sino. Na fundição, Teo percebe que a liga do sino anterior serviu para fazer a chave da sua casa."
 ],
 [
  "Três badaladas",
  "vida",
  "Na ceia, o sino de baixo responde ao de cima. Íris quer tocar o alarme real para que a vila ouça. O barco hospital precisa do mesmo sinal para atracar."
 ],
 [
  "Tinta de maré",
  "produção",
  "Uma folha recuperada do arquivo escurece na salmoura. Use conserva, amostra ou recibo da doca. Aparecem os pagamentos das duas lojas."
 ],
 [
  "A testemunha errada",
  "conversa",
  "Benta admite que assinou as primeiras transferências. Mostra uma fatura da enfermaria com o nome do irmão de Mina. O desvio também o manteve vivo."
 ],
 [
  "Os nove níveis",
  "serviço",
  "Reconstrua a escala dos faróis. Cada selo reduz o trabalho de campo. Uma rede de entregas e uma expedição contratada permitem completar a escala sem descer."
 ],
 [
  "A quinta coluna",
  "vida",
  "O lugar destinado ao nome de quem recebeu o aluguel está sempre em branco. Aída aparece no cais. “Você comprou a terra porque eu sabia que ninguém daqui assinaria.”"
 ],
 [
  "Cama de passagem",
  "produção",
  "Aída não pede a casa de volta. Pede abrigo para doze portas marcadas a giz. São as entradas que precisam ficar secas para que as pessoas possam sair."
 ],
 [
  "Rua de rodas",
  "serviço",
  "Projete com Rui um mercado de carroças. Pode abastecê-lo, forjar eixos ou pagar os condutores. Cada loja escolhe quantos empregados vai ceder."
 ],
 [
  "Dia de folga",
  "conversa",
  "Quem contratou alguém ouve a versão da história de seu funcionário. Quem trabalha só recebe a visita de Sol, que sustenta três casas com dois turnos."
 ],
 [
  "A procissão das camas",
  "vida",
  "As camas atravessam a praça. Na cabeceira da última, Mina encontra a placa do seu primeiro quarto. Um espaço de depósito pode virar moradia ou oficina."
 ],
 [
  "Um minuto emprestado",
  "conversa",
  "Sol adianta todos os relógios do mercado. Pela primeira vez os carregadores pegam a barca antes de encerrar o turno. Gaspar perde uma entrega importante."
 ],
 [
  "O preço da hora",
  "serviço",
  "Cubra uma escala com trabalho próprio ou renove contratos. Teo mostra as contas. O frete barato é pago em espera pelos barqueiros."
 ],
 [
  "Cinco lanternas",
  "produção",
  "Alimente as equipes de medição ou forneça equipamento. As lanternas revelam uma segunda corrente por baixo da fazenda. A água pode voltar ao antigo leito, levando a terra fértil."
 ],
 [
  "A última barca",
  "vida",
  "Dora propõe fechar cedo. Gaspar oferece pagar o transporte. Os dois pedem exclusividade. A assembleia também aceita um cais sem bandeira, mantido por turnos."
 ],
 [
  "Uma manhã sem rio",
  "vida",
  "O rio some por onze minutos. Peixes ficam sobre a calçada. Ao contrário do que diziam os mapas, a água está sendo puxada para cima."
 ],
 [
  "A oficina do fundo",
  "produção",
  "Mina abre a caixa dos antigos reguladores. Peças de oficina, cestos trançados e redes de pesca acabam servindo ao mesmo teste."
 ],
 [
  "A prova do vizinho",
  "conversa",
  "Convide uma pessoa de quem discorda para conduzir o ensaio. Se os rivais se tornaram amigos, eles pedem garantias juntos. Se romperam, duas equipes se recusam a usar a mesma entrada."
 ],
 [
  "O pomar da fotografia",
  "serviço",
  "Durante o ensaio, a água chega exatamente à linha branca da foto. Era sal nos galhos. Aída pede que você salve o pomar. Mina pede que você olhe debaixo dele."
 ],
 [
  "O turno sem dono",
  "serviço",
  "Quem foi ajudado assume uma tarefa da evacuação. Cada ausência tem uma alternativa contratável ou manual. Ninguém precisa se casar, enriquecer ou vencer todos os guardiões."
 ],
 [
  "A audiência molhada",
  "conversa",
  "Benta lê a matrícula das duas unidades. A chave é de uma comporta com duas fechaduras. Uma abre com a sua peça. Mina carrega a outra no pescoço."
 ],
 [
  "Até a última caixa",
  "produção",
  "O último carregamento é pessoal. Entregue uma lembrança do ofício que sustentou sua viagem. A pessoa mais próxima do jogador traz a caixa de volta vazia, pronta para o recomeço."
 ],
 [
  "O voto de baixo",
  "vida",
  "Mina não entrega a chave. Gira a dela primeiro. Os dois lados podem abrir um leito comum ou manter o sistema de bombas. A ata incorpora os compromissos assumidos ao longo dos anos."
 ]
]
const OPTIONS = [
 [
  "Abrir o quintal",
  "Mina organiza uma feira matinal e a chácara recebe mais gente. Uma faixa do terreno se torna caminho público.",
  "Instalar o guincho",
  "A guilda paga o frete e vende madeira barata. Mina precisa de um passe para subir depois das seis."
 ],
 [
  "Assinar a denúncia",
  "As lojas devolvem parte da taxa, Zeca perde publicidade e passa a cobrar pelos anúncios.",
  "Negociar a devolução",
  "O jornal mantém os empregos e os preços de atacado caem. Quem já pagou precisa provar o prejuízo."
 ],
 [
  "Chamar as famílias",
  "Novos fregueses conhecem a praça. O hospital perde a janela de descarga e pede provisões.",
  "Reservar o cais",
  "Lia recebe remédios e atende de graça. A Rua Baixa espera e decide vender parte do pescado fora."
 ],
 [
  "Registrar a dívida",
  "O aluguel começa a voltar. O caixa das obras perde recursos e as reformas encarecem.",
  "Pagar primeiro a obra",
  "A vila melhora as oficinas. As famílias exigem garantia de moradia antes da próxima cheia."
 ],
 [
  "Entregar as chaves",
  "A rua volta a ter endereço. Os estoques encolhem e o preço das sementes sobe.",
  "Manter o depósito",
  "As compras coletivas barateiam insumos. Aluguéis pressionam quem trabalha por diária."
 ],
 [
  "Pagar a travessia",
  "Há clientes até tarde. Cresce a despesa dos estabelecimentos e os turnos exigem mais descanso.",
  "Encurtar o expediente",
  "O bairro se reúne no começo da noite. Diminui a receita do balcão e melhora o serviço diurno."
 ],
 [
  "Romper o dique de teste",
  "As mudas se perdem e o bairro ganha tempo para sair. A próxima colheita vale mais.",
  "Reforçar a barreira",
  "O pomar rende uma safra de emergência e o bairro precisa de mais viagens de evacuação."
 ],
 [
  "Devolver o rio",
  "O pomar vira várzea e as casas de baixo ganham ruas secas. A vila troca frete barato por pesca e turismo.",
  "Manter as bombas",
  "A terra continua fértil e as oficinas mantêm o ritmo. Uma equipe precisa cuidar das comportas, mesmo no inverno."
 ]
]
const NPC = [
 [
  "Benta",
  "Escrivã",
  "Cópia carbono",
  "O pai lhe ensinou a escrever recibos antes do próprio nome. Quer refazer uma folha do arquivo sem apagar a rasura. Entregue papel à biblioteca e a dívida vira consulta pública, ou preserve o original no cofre e ganhe a confiança da família.",
  "A letra B é de baixo. Um dia ainda vai ser de bairro.",
  "sopa"
 ],
 [
  "Mina",
  "Barqueira",
  "Uma dúzia inteira",
  "Criou galinhas num barco para que não se afogassem de novo. Leve ovos ao cais. Pode vender a primeira ninhada para comprar tábuas ou oferecê-la à escola e ganhar uma visita semanal.",
  "A maré anda mais depressa quando o barco está vazio.",
  "ovo"
 ],
 [
  "Dora",
  "Dona da Casa Fio",
  "O fiado de ontem",
  "Aprendeu contas com a mãe de Gaspar. Anota as dívidas a lápis e apaga algumas em segredo. Um cesto pode quitar uma conta específica ou abastecer o fundo coletivo. O devedor pode preferir pagar.",
  "Quer ouvir um segredo de loja? Preço baixo também vence amanhã.",
  "colheita"
 ],
 [
  "Gaspar",
  "Dono do Barlavento",
  "O gelo da praça",
  "Pagou a primeira carroça com a venda de seu violino. Entregue ferragens para consertar o freio. Assumir o erro em público traz músicos para a praça. Ocultá-lo preserva o contrato de frete.",
  "Eu não desconto por bondade. Tenho dois barcos para descarregar.",
  "lâmina"
 ],
 [
  "Nilo",
  "Pescador",
  "O peixe de barro",
  "Reconhece a água pelo cheiro desde que o barco encalhou em pleno mercado. Uma cesta para iscas revela o velho canal. Divulgue a rota para aliviar o preço do peixe ou proteja a desova.",
  "O rio de hoje está com gosto de telha.",
  "colheita"
 ],
 [
  "Zeca",
  "Tipógrafo",
  "Última coluna",
  "O cupom pagou o parto de sua filha. Leve tinta mineral à oficina. Pode publicar os nomes de quem encomendou o corte ou abrir espaço para as cartas da Rua Baixa.",
  "Deixei dois dedos de margem para as coisas que não tive coragem de dizer.",
  "minério"
 ],
 [
  "Íris",
  "Cozinheira",
  "O ponto da mãe",
  "Conserva uma panela sem cabo para reconhecer a receita pelo som. Leve sopa à mesa vazia. Servir a receita em público atrai turistas. Guardar a ceia para os barqueiros cria uma tradição íntima.",
  "A sopa da minha mãe fazia três barulhos antes de ferver.",
  "sopa"
 ],
 [
  "Teo",
  "Ferreiro",
  "O sino quebrado",
  "Tem medo do toque que anunciou o acidente do pai. Dê uma lâmina para ensaiar a liga. Transformar o metal em ferramenta acelera a oficina. Refazer o sino melhora os avisos de maré.",
  "Se eu disser que está pronto, espere esfriar assim mesmo.",
  "lâmina"
 ],
 [
  "Lia",
  "Enfermeira",
  "A carta sem selo",
  "Ficou na enfermaria por gratidão e sonha conhecer o mundo. Leve ovos ao barco hospital. Uma bolsa de viagem muda seus horários. Uma clínica nova chama outro profissional.",
  "Passei anos ouvindo o motor daquele barco pela janela.",
  "ovo"
 ],
 [
  "Rui",
  "Carpinteiro",
  "Portas para onde",
  "Marca a altura dos filhos dos clientes nos batentes que recupera. Entregue madeira. Reusar os batentes barateia casas. Expor as marcas transforma a oficina em memorial.",
  "Uma casa começa onde alguém riscou a primeira medida.",
  "madeira"
 ],
 [
  "Sol",
  "Carregadora",
  "A hora roubada",
  "Vive com a mãe e divide dois empregos com um irmão que trabalha à noite. Leve uma marmita. Defender o descanso melhora a eficiência. Pagar uma barca extra prolonga o comércio.",
  "Se me der um relógio, eu vendo. Se me der uma hora, eu guardo.",
  "sopa"
 ],
 [
  "Aída",
  "Antiga proprietária",
  "A chave torta",
  "Acompanhou o barco hospital para fugir das reuniões, depois ficou porque era necessária. Leve metal ao cais. Pedir desculpas em público a reconcilia com parte da rua. Exigir reparação compra materiais para os vizinhos.",
  "Plantei o pomar para segurar o mundo no lugar. Deu errado.",
  "minério"
 ]
]
const ENDS = [
 [
  "A feira flutuante",
  "Rio livre, maioria dos moradores",
  "Ao amanhecer sua cerca boia na praça. Mina amarra a primeira barraca numa das tábuas. Aída compra seis ovos e pede o recibo em nome da Rua Baixa. O papel não cabe no bolso. Ela dobra duas vezes e ri. A feira traz mais visitas e o solo perde parte da produção intensiva."
 ],
 [
  "A margem de aluguel",
  "Rio livre, maioria dos concessionários",
  "Há um lindo passeio no lugar das docas. Para alcançar o rio, Mina mostra uma carteirinha. Rui fabrica um portão sem fechadura em protesto. A vila exporta caro, os aluguéis sobem e uma linha de favores pode transformar o passeio em passagem pública."
 ],
 [
  "A casa das chaves",
  "Bombas, maioria dos moradores",
  "Benta divide a chave em doze cópias. No primeiro turno Sol acorda o jogador às quatro. “Você queria que todos tivessem voz. Hoje é sua vez de ouvir esse motor.” As lojas pagam a escala, a produção melhora e há mutirões de manutenção."
 ],
 [
  "A cidade de vidro",
  "Bombas, maioria dos concessionários",
  "A praça reflete os telhados nas vitrines novas. Debaixo do piso de vidro uma menina desenha uma escada no vapor. Gaspar interrompe a inauguração para abrir o alçapão. A menina sobe por vontade própria. A oficina recebe encomendas maiores e o bairro passa a disputar o valor da tarifa."
 ]
]
