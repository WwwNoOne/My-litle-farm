-- Constructor de modelos de NPC (herramienta de arte, no es código del juego).
-- Se ejecuta en modo Edit por MCP o barra de comandos; no se sincroniza con Rojo.
-- Viste copias de los cuerpos de Workspace (chica_v1, chica_v2, chico_v1, chico_v2, Chico_v3) con piezas del catálogo
-- y las deja en Workspace.NPC_Modelos. Reemplaza el modelo anterior del mismo nombre.
--
-- Pieza: { assetId, tinte?, Scale = ?, Lift = ?, Push = ?, Side = ? }
--   tinte = "RRGGBB": multiplica la textura (sobre prendas blancas da el color exacto).
--   Scale (número o Vector3), Lift (studs hacia arriba), Push (hacia delante) y Side (hacia la derecha del
--   personaje; negativo, hacia su izquierda) ajustan accesorios rígidos, como un gorro sobre el cabello.
--   El orden de la lista es el orden de las capas: el calzado va antes que el pantalón.
-- Width (opcional, en la receta) multiplica el ancho y el fondo del cuerpo: 1.2 para la complexión robusta.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

-- Nombres que se van a construir, por ejemplo { "Moe_A", "Moe_B" }. Vacío: todos.
local ONLY = {}

local RECIPES = {
	{
		Name = "Mia_A",
		Base = "chica_v1",
		Skin = "F0D0B4",
		Head = 111922343506193,
		Items = {
			{ 138573672732898, "FFD29A" }, -- cabello con coleta baja
			{ 81117929649471 }, -- bota izquierda
			{ 99187796450382 }, -- bota derecha
			{ 9240752338, "FFF3DC" }, -- blusa
			{ 129517334008266 }, -- peto
			{ 126734861036373, "9DB58A" }, -- pañuelo
		},
	},
	{
		Name = "Mia_B",
		Base = "chica_v1",
		Skin = "F0D0B4",
		Head = 111922343506193,
		Items = {
			{ 127929577729467, "FFD29A" }, -- cabello suelto con lazo
			{ 9481782649, "8A5F42" }, -- zapato izquierdo
			{ 9481786623, "8A5F42" }, -- zapato derecho
			{ 9240752338 }, -- blusa
			{ 124530277190165 }, -- falda
			{ 132330434521145, "FFC2A3" }, -- cárdigan
		},
	},
	{
		Name = "Lucas_A",
		Base = "chico_v1",
		Skin = "E2B893",
		Head = 76760002681369,
		Items = {
			{ 12652864180 }, -- cabello
			{ 83217348835032 }, -- bota izquierda
			{ 123753904738426 }, -- bota derecha
			{ 9178390557, "FFF3DC" }, -- camiseta
			{ 102029225733100, "B8B8C4" }, -- jeans
			{ 106413831802884, "D8DC9A" }, -- camisa
			{ 128855834539688 }, -- cinturón de herramientas
		},
	},
	{
		Name = "Lucas_B",
		Base = "chico_v1",
		Skin = "E2B893",
		Head = 76760002681369,
		Items = {
			{ 12652864180 }, -- cabello
			{ 9481782649, "DCC49C" }, -- zapatilla izquierda
			{ 9481786623, "DCC49C" }, -- zapatilla derecha
			{ 82771586418021 }, -- pantalón
			{ 6984769289 }, -- suéter
		},
	},
	{
		Name = "Luna_A",
		Base = "chica_v1",
		Skin = "EFD5C6",
		Head = 139407746422722,
		Items = {
			{ 139851099242736 }, -- cabello con mechón violeta
			{ 82684345207962 }, -- medias
			{ 115258938601027 }, -- zapato izquierdo
			{ 116980402163429 }, -- zapato derecho
			{ 125102592179778, "FFF3DC" }, -- blusa
			{ 9511964807 }, -- falda
			{ 12294385012 }, -- delantal
			{ 9181381265 }, -- horquilla de luna
		},
	},
	{
		Name = "Luna_B",
		Base = "chica_v1",
		Skin = "EFD5C6",
		Head = 139407746422722,
		Items = {
			{ 139851099242736 }, -- cabello con mechón violeta
			{ 82684345207962 }, -- medias
			{ 132000007753238 }, -- botín con hebillas
			{ 117669307561753 }, -- botín con hebillas
			{ 131899781262385 }, -- blusa negra
			{ 95954448701766 }, -- falda corta plisada
			{ 82945782335084 }, -- chaqueta corta violeta
			{ 133479859901650 }, -- collar de media luna
			{ 17814695778 }, -- pendientes
		},
	},
	{
		Name = "Gabriel_A",
		Base = "chico_v2",
		Skin = "E8BE98",
		Head = 128206286199777,
		Items = {
			{ 92677228189347, "FFBE8C" }, -- cabello cobrizo
			{ 83217348835032 }, -- bota izquierda
			{ 123753904738426 }, -- bota derecha
			{ 137067729176147 }, -- pantalón de trabajo
			{ 114587731826475, "2E6070" }, -- camisa
			{ 79818107490803, "E09A34" }, -- chaleco con bolsillos
			{ 130603583538372, nil, Scale = 1.15, Lift = 0.12 }, -- casco con lámpara
			{ 14449179297 }, -- gafas transparentes
			{ 130069630799217 }, -- pico
		},
	},
	{
		Name = "Gabriel_B",
		Base = "chico_v2",
		Skin = "E8BE98",
		Head = 128206286199777,
		Items = {
			{ 92677228189347, "FFBE8C" }, -- cabello cobrizo
			{ 136121012730023, "88A4B8" }, -- camiseta
			{ 84686856958118 }, -- pantalón beige
			{ 107714229045896 }, -- bota
			{ 111732389052627 }, -- bota
			{ 73054307369797 }, -- chaqueta con borrego
			{ 10570335902, "8A6848" }, -- mochila
		},
	},
	{
		Name = "Santiago_A",
		Base = "chico_v2",
		Skin = "DDB08C",
		Head = 99679968903384,
		Items = {
			{ 104232679768129 }, -- cabello gris
			{ 12331854915 }, -- pantalón
			{ 108125842138411, "70706C" }, -- bota de goma
			{ 79785808201672, "70706C" }, -- bota de goma
			{ 85145825841461 }, -- suéter azul marino
			{ 121971626418260 }, -- impermeable
			{ 96657895046470, nil, Scale = 1.1, Lift = 0.06 }, -- gorro de lana
			{ 88392948117348, nil, Scale = 0.92, Lift = -0.14 }, -- barba canosa
			{ 97817367906461 }, -- bolsa de aparejos
		},
	},
	{
		Name = "Santiago_B",
		Base = "chico_v2",
		Skin = "DDB08C",
		Head = 99679968903384,
		Items = {
			{ 104232679768129 }, -- cabello gris
			{ 132600307408967 }, -- zapato náutico
			{ 109623691187482 }, -- zapato náutico
			{ 109486091530465 }, -- pantalón arena
			{ 9507308347, "FFF0D4" }, -- jersey de rayas
			{ 79818107490803, "84A89C" }, -- chaleco verde mar
			{ 119412220361330, nil, Scale = 1.15, Lift = 0.06 }, -- gorro de punto
			{ 88392948117348, nil, Scale = 0.92, Lift = -0.14 }, -- barba canosa
			{ 126734861036373, "D2A050" }, -- pañuelo
		},
	},
	{
		Name = "Manolin_A",
		Base = "Chico_v3",
		Skin = "EBC6A4",
		Head = 71626727777024,
		Items = {
			{ 72111081853913 }, -- cabello ondulado
			{ 12331854915 }, -- pantalón marino
			{ 127661852560805 }, -- bota de goma
			{ 81784250443406 }, -- bota de goma
			{ 120764108021325 }, -- camiseta de rayas
			{ 12939007732, "7C9CC8" }, -- chaqueta azul
			{ 78835756701571, nil, Scale = 1.2, Lift = 0.16 }, -- gorra amarilla
			{ 74747272542656 }, -- bolsa
		},
	},
	{
		Name = "Manolin_B",
		Base = "Chico_v3",
		Skin = "EBC6A4",
		Head = 71626727777024,
		Items = {
			{ 72111081853913 }, -- cabello ondulado
			{ 103159715472954, "F6EAD4" }, -- zapatilla
			{ 112925180607259, "F6EAD4" }, -- zapatilla
			{ 122449514696151 }, -- pantalón corto
			{ 136121012730023 }, -- camiseta
			{ 97018397328006, "62BDB6" }, -- cárdigan
		},
	},
	{
		Name = "Claudia_A",
		Base = "chica_v1",
		Skin = "E9C6A8",
		Head = 122873564248211,
		Items = {
			{ 105061488190022, "8E8FA6" }, -- cabello con moño
			{ 72851284062981 }, -- mocasín
			{ 133625259160102 }, -- mocasín
			{ 16202732049, "FFF3DC" }, -- blusa de cuello alto; antes que el pantalón para quedar por dentro
			{ 77706523937549 }, -- pantalón recto
			{ 77594684233371 }, -- chaleco burdeos con botones dorados
			{ 98305336423284, nil, Push = 0.12 }, -- broche
		},
	},
	{
		Name = "Claudia_B",
		Base = "chica_v1",
		Skin = "E9C6A8",
		Head = 122873564248211,
		Items = {
			{ 86083471900141, "8E8FA6" }, -- recogido relajado
			{ 105805309713837 }, -- mocasín
			{ 116342313407633 }, -- mocasín
			{ 123331364353509, "C8B49C" }, -- falda beige oscuro
			{ 16141023678, "FFF3DC" }, -- blusa
			{ 130444246073446 }, -- chaqueta burdeos
			{ 104176180182174 }, -- pendientes dorados
		},
	},
	{
		Name = "Moe_A",
		Base = "chico_v2",
		Skin = "E3BC98",
		Head = 134061122632738,
		Items = {
			{ 89685680500758 }, -- cabello negro hacia un lado
			{ 130428903152792 }, -- zapato marrón
			{ 126037356959316 }, -- zapato marrón
			{ 16141023678, "4C7240" }, -- camisa verde del Mercado
			{ 112226869293470 }, -- vaqueros
			{ 81940141751750, "B8C8B8", Scale = 1.2, Lift = 0.12 }, -- gorra verde
		},
	},
	{
		Name = "Moe_B",
		Base = "chico_v2",
		Skin = "E3BC98",
		Head = 134061122632738,
		Items = {
			{ 89685680500758 }, -- cabello negro hacia un lado
			{ 132873646408768 }, -- zapatilla negra
			{ 108290653156216 }, -- zapatilla negra
			{ 71798600764442 }, -- vaqueros
			{ 138173178628332 }, -- camisa verde abierta sobre camiseta blanca
		},
	},
	{
		Name = "Larry_A",
		Base = "chico_v2",
		Skin = "F0CDB0",
		Head = 138501755770324,
		Items = {
			{ 132297694217305 }, -- cabello cobrizo
			{ 83217348835032 }, -- bota izquierda
			{ 123753904738426 }, -- bota derecha
			{ 16141023678, "4C7240" }, -- camisa verde del Mercado
			{ 112226869293470 }, -- vaqueros
			{ 81940141751750, "B8C8B8", Scale = 1.3, Lift = 0.14 }, -- gorra verde
			{ 118240628096043, nil, Lift = -0.22, Push = 0.1 }, -- pecas
		},
	},
	{
		Name = "Larry_B",
		Base = "chico_v2",
		Skin = "F0CDB0",
		Head = 138501755770324,
		Items = {
			{ 132297694217305 }, -- cabello cobrizo
			{ 9481782649, "F6EAD4" }, -- zapatilla izquierda
			{ 9481786623, "F6EAD4" }, -- zapatilla derecha
			{ 84686856958118, "B87858" }, -- pantalón marrón teja
			{ 107796969013691, "E0A058" }, -- suéter ocre
			{ 118240628096043, nil, Lift = -0.22, Push = 0.1 }, -- pecas
		},
	},
	{
		Name = "Curly_A",
		Base = "Chico_v3",
		Skin = "F0D2B8",
		Head = 103777677025102,
		Items = {
			{ 90693899828905, "D0D2D2" }, -- cabello con rizos
			{ 132677076026659 }, -- zapatilla oscura
			{ 136166364291284 }, -- zapatilla oscura
			{ 16141023678, "4C7240" }, -- camisa verde del Mercado
			{ 112226869293470 }, -- vaqueros
			{ 81940141751750, "B8C8B8", Scale = 1.2, Lift = 0.12 }, -- gorra verde
		},
	},
	{
		Name = "Curly_B",
		Base = "Chico_v3",
		Skin = "F0D2B8",
		Head = 103777677025102,
		Items = {
			{ 90693899828905, "D0D2D2" }, -- cabello con rizos
			{ 103233389943683 }, -- zapatilla blanca
			{ 99544832767469 }, -- zapatilla blanca
			{ 82771586418021 }, -- pantalón oscuro
			{ 136121012730023, "FFF3DC" }, -- camiseta
			{ 9066274951, "BCC2C8" }, -- chaqueta corta
			{ 133691669884709, "B8D0FF", Scale = 1.15, Lift = 0.12 }, -- gorra
		},
	},
	{
		Name = "Alfred_A",
		Base = "chico_v1",
		Skin = "E8C4A4",
		Head = 96579348321887,
		Items = {
			{ 13743113117 }, -- cabello gris hacia atrás
			{ 71917170440817, nil, Scale = 0.65, Lift = -0.25, Push = 0.03 }, -- bigote cano
			{ 83217348835032 }, -- bota izquierda
			{ 123753904738426 }, -- bota derecha
			{ 16141023678, "FFF3DC" }, -- camisa
			{ 129504656837134 }, -- pantalón de pana marrón
			{ 15006384462 }, -- camisa de cuadros verde
			{ 15209029728 }, -- sombrero de paja
		},
	},
	{
		Name = "Alfred_B",
		Base = "chico_v1",
		Skin = "E8C4A4",
		Head = 96579348321887,
		Items = {
			{ 13743113117 }, -- cabello gris hacia atrás
			{ 71917170440817, nil, Scale = 0.65, Lift = -0.25, Push = 0.03 }, -- bigote cano
			{ 130428903152792 }, -- zapato izquierdo
			{ 126037356959316 }, -- zapato derecho
			{ 16141023678, "FFF3DC" }, -- camisa
			{ 129504656837134 }, -- pantalón de pana marrón
			{ 9047259971 }, -- cárdigan verde
			{ 112453010127056, nil, Scale = 0.8, Push = 0.12 }, -- broche de rosa
		},
	},
	{
		Name = "Juan_A",
		Base = "chico_v2",
		Width = 1.2,
		Skin = "D9A882",
		Head = 82045525643540,
		Items = {
			{ 100632363678796 }, -- cabello negro corto
			{ 83217348835032 }, -- bota izquierda
			{ 123753904738426 }, -- bota derecha
			{ 16141023678, "5F7690" }, -- camisa
			{ 105512846064678 }, -- pantalón cargo negro
			{ 99980508513220 }, -- cinturón de herramientas
		},
	},
	{
		Name = "Juan_B",
		Base = "chico_v2",
		Width = 1.2,
		Skin = "D9A882",
		Head = 82045525643540,
		Items = {
			{ 100632363678796 }, -- cabello negro corto
			{ 8044843668 }, -- zapato izquierdo
			{ 8044852814 }, -- zapato derecho
			{ 9178390557, "2C3A56" }, -- camiseta
			{ 82771586418021 }, -- pantalón carbón
			{ 102078573686470 }, -- chaqueta gris
		},
	},
	{
		Name = "Sara_A",
		Base = "chica_v1",
		Skin = "EBC2A2",
		Head = 84420081118925,
		Items = {
			{ 103881264265486 }, -- coleta alta
			{ 136355631730178 }, -- bota izquierda
			{ 79108413144055 }, -- bota derecha
			{ 16141023678, "8E3B2E" }, -- camisa
			{ 105512846064678 }, -- pantalón cargo negro
			{ 128855834539688 }, -- cinturón de herramientas
			{ 18416747658 }, -- gafas de trabajo
		},
	},
	{
		Name = "Sara_B",
		Base = "chica_v1",
		Skin = "EBC2A2",
		Head = 84420081118925,
		Items = {
			{ 76216552630608 }, -- coleta suelta
			{ 136355631730178 }, -- bota izquierda
			{ 79108413144055 }, -- bota derecha
			{ 9178390557, "FFF3DC" }, -- camiseta
			{ 83922983623015 }, -- pantalón cargo
			{ 119872385408221 }, -- chaqueta vaquera negra
			{ 126734861036373, "A0452E" }, -- pañuelo
		},
	},
	{
		Name = "MeiWei_A",
		Base = "chico_v1",
		Skin = "EAC7A6",
		Head = 108634303593115,
		Items = {
			{ 138085746491948 }, -- cabello negro liso
			{ 132677076026659 }, -- zapato izquierdo
			{ 136166364291284 }, -- zapato derecho
			{ 82771586418021 }, -- pantalón carbón
			{ 11332013358 }, -- chaqueta de chef
			{ 126734861036373, "4E8A72" }, -- pañuelo
		},
	},
	{
		Name = "MeiWei_B",
		Base = "chico_v1",
		Skin = "EAC7A6",
		Head = 108634303593115,
		Items = {
			{ 138085746491948 }, -- cabello negro liso
			{ 101562467358899 }, -- mocasín izquierdo
			{ 119633108661285 }, -- mocasín derecho
			{ 9178390557, "FFF3DC" }, -- camiseta
			{ 102692448397463 }, -- pantalón beige
			{ 106413831802884, "9CD8C0" }, -- sobrecamisa jade
			{ 6838821291 }, -- bolso de tela
		},
	},
	{
		Name = "ChenBao_A",
		Base = "chico_v2",
		Width = 1.2,
		Skin = "EDC9A8",
		Head = 105170199240982,
		Items = {
			{ 16200330610, nil, Lift = 0.13 }, -- cabello negro con flequillo
			{ 130428903152792 }, -- zapato izquierdo
			{ 126037356959316 }, -- zapato derecho
			{ 16141023678 }, -- camisa
			{ 84686856958118, "F0DCB8" }, -- pantalón beige
			{ 126734861036373, "D9793A" }, -- pañuelo
			{ 96968594526885, nil, Scale = 1.3, Lift = 0.2, Push = 0.06 }, -- gorro de panadero
		},
	},
	{
		Name = "ChenBao_B",
		Base = "chico_v2",
		Width = 1.2,
		Skin = "EDC9A8",
		Head = 105170199240982,
		Items = {
			{ 16200330610, nil, Lift = 0.13 }, -- cabello negro con flequillo
			{ 130428903152792 }, -- zapato izquierdo
			{ 126037356959316 }, -- zapato derecho
			{ 9178390557, "FFF3DC" }, -- camiseta
			{ 129504656837134 }, -- pantalón de pana marrón
			{ 128018846858365 }, -- chaqueta caramelo
			{ 78515030577460, nil, Scale = 0.7 }, -- barra de pan a la espalda
		},
	},
	{
		Name = "Victor_A",
		Base = "chico_v2",
		Width = 1.2,
		Skin = "E0B08A",
		Head = 117943812672377,
		Items = {
			{ 115163660590487, "C49A74" }, -- cabello castaño
			{ 115278624827863, nil, Lift = -0.17, Push = 0.02 }, -- barba corta
			{ 83217348835032 }, -- bota izquierda
			{ 123753904738426 }, -- bota derecha
			{ 139538404561576 }, -- camisa de cuadros
			{ 12750682429 }, -- peto vaquero
		},
	},
	{
		Name = "Victor_B",
		Base = "chico_v2",
		Width = 1.2,
		Skin = "E0B08A",
		Head = 117943812672377,
		Items = {
			{ 115163660590487, "C49A74" }, -- cabello castaño
			{ 115278624827863, nil, Lift = -0.17, Push = 0.02 }, -- barba corta
			{ 83217348835032 }, -- bota izquierda
			{ 123753904738426 }, -- bota derecha
			{ 10074419199 }, -- pantalón verde oliva
			{ 120687760321341 }, -- suéter de punto
		},
	},
	{
		Name = "Lucien_A",
		Base = "chico_v1",
		Skin = "F5DCC8",
		Head = 78804435080558,
		Items = {
			{ 113250345428182 }, -- cabello plateado
			{ 8044843668 }, -- zapato izquierdo
			{ 8044852814 }, -- zapato derecho
			{ 16202732049 }, -- camisa de cuello alto
			{ 82771586418021 }, -- pantalón carbón
			{ 118787271901834 }, -- chaleco azul noche
			{ 137195362750920, nil, Scale = 0.75 }, -- cinta métrica al cuello
			{ 90562694879523, nil, Scale = 0.8, Lift = -0.45, Push = 0.12 }, -- reloj de cadena
			{ 18598324376 }, -- pendientes
		},
	},
	{
		Name = "Lucien_B",
		Base = "chico_v1",
		Skin = "F5DCC8",
		Head = 78804435080558,
		Items = {
			{ 113250345428182 }, -- cabello plateado
			{ 139386639102417 }, -- zapato izquierdo
			{ 137085422374727 }, -- zapato derecho
			{ 16141023678 }, -- camisa
			{ 82771586418021, "8A6A92" }, -- pantalón carbón
			{ 96640996467345 }, -- chaqueta ciruela
			{ 105099482300822 }, -- pañuelo de cuello con gema
			{ 102136150178092, nil, Scale = 0.45, Side = -0.45, Lift = 0.05, Push = 0.12 }, -- broche de estrella
			{ 18598324376 }, -- pendientes
		},
	},
	{
		Name = "Amelia_A",
		Base = "chica_v1",
		Skin = "F2D2B4",
		Head = 95284746356661,
		Items = {
			{ 137494246338134, "FFDDA8", Lift = 0.1 }, -- cabello miel con trenza
			{ 9481782649, "8A5F42" }, -- zapato izquierdo
			{ 9481786623, "8A5F42" }, -- zapato derecho
			{ 125102592179778, "FFF3DC" }, -- blusa
			{ 123331364353509, "F0DCB8" }, -- falda recta
			{ 12294385012 }, -- delantal, igual que el de Luna
			{ 121613015422294, nil, Scale = 0.35, Side = -0.05, Lift = 0.3, Push = 0.38 }, -- pin de abeja
		},
	},
	{
		Name = "Amelia_B",
		Base = "chica_v1",
		Skin = "F2D2B4",
		Head = 95284746356661,
		Items = {
			{ 137494246338134, "FFDDA8", Lift = 0.1 }, -- cabello miel con trenza
			{ 9481782649, "8A5F42" }, -- zapato izquierdo
			{ 9481786623, "8A5F42" }, -- zapato derecho
			{ 9178390557, "FFF3DC" }, -- camiseta
			{ 123331364353509, "FFF3DC" }, -- falda recta
			{ 138977561134237, "FFDC90" }, -- cárdigan amarillo
			{ 89740687640998 }, -- bolso
		},
	},
	{
		Name = "Sofia_A",
		Base = "chica_v1",
		Skin = "F6DCC8",
		Head = 115399713898030,
		Items = {
			{ 114063521063622 }, -- cabello dorado con lazo azul
			{ 9481782649, "FFF8E8" }, -- zapato izquierdo
			{ 9481786623, "FFF8E8" }, -- zapato derecho
			{ 94763996558150 }, -- vestido celeste
			{ 130943569891823 }, -- colgante de flor
		},
	},
	{
		Name = "Sofia_B",
		Base = "chica_v1",
		Skin = "F6DCC8",
		Head = 115399713898030,
		Items = {
			{ 114063521063622 }, -- cabello dorado con lazo azul
			{ 9481782649, "FFF8E8" }, -- zapato izquierdo
			{ 9481786623, "FFF8E8" }, -- zapato derecho
			{ 124204563486240 }, -- blusa de volantes
			{ 125374651132871 }, -- falda celeste
			{ 91168237082118 }, -- bolso con flor
		},
	},
	{
		Name = "Madeline_A",
		Base = "chica_v1",
		Skin = "EFCDB0",
		Head = 138732076636761,
		Items = {
			{ 15930264850 }, -- moño bajo
			{ 105805309713837 }, -- zapato izquierdo
			{ 116342313407633 }, -- zapato derecho
			{ 16141023678, "FFF3DC" }, -- camisa
			{ 123331364353509, "8A6248" }, -- falda recta
			{ 9047259971, "C0BCB8" }, -- cárdigan salvia
			{ 71418544001640 }, -- collar
		},
	},
	{
		Name = "Madeline_B",
		Base = "chica_v1",
		Skin = "EFCDB0",
		Head = 138732076636761,
		Items = {
			{ 15930264850 }, -- moño bajo
			{ 105805309713837 }, -- zapato izquierdo
			{ 116342313407633 }, -- zapato derecho
			{ 9178390557, "8E5E7E" }, -- camiseta
			{ 123331364353509, "A06A8E" }, -- falda recta
			{ 87591379259506, "FFF3DC" }, -- chaqueta marfil
			{ 111688708659084, nil, Scale = 0.5, Push = 0.08 }, -- broche
		},
	},
	{
		Name = "Nicolas_A",
		Base = "Chico_v3",
		Skin = "E6BE98",
		Head = 100804506401518,
		Items = {
			{ 138130607002070 }, -- coleta baja
			{ 83217348835032 }, -- bota izquierda
			{ 123753904738426 }, -- bota derecha
			{ 118294675487778 }, -- camisa de lino
			{ 84686856958118, "B08058" }, -- pantalón tierra
			{ 79818107490803, "2C6468" }, -- chaleco petróleo
		},
	},
	{
		Name = "Nicolas_B",
		Base = "Chico_v3",
		Skin = "E6BE98",
		Head = 100804506401518,
		Items = {
			{ 138130607002070 }, -- coleta baja
			{ 8044843668 }, -- zapato izquierdo
			{ 8044852814 }, -- zapato derecho
			{ 16141023678 }, -- camisa
			{ 82771586418021 }, -- pantalón carbón
			{ 127387601624692 }, -- chaleco negro
			{ 130447456110564, "907078" }, -- chaqueta burdeos
		},
	},
	{
		Name = "Flora_A",
		Base = "chica_v1",
		Skin = "EBCDB0",
		Head = 86018658263339,
		Items = {
			{ 93732677127729, "3E7A52" }, -- cabello verde
			{ 136355631730178 }, -- bota izquierda
			{ 79108413144055 }, -- bota derecha
			{ 139184194948025 }, -- vestido de hojas
			{ 122732141492849 }, -- cinturón con bolsa
			{ 10967161981 }, -- capa corta de hojas
			{ 112763625845294 }, -- corona de hojas
		},
	},
	{
		Name = "Flora_B",
		Base = "chica_v1",
		Skin = "EBCDB0",
		Head = 86018658263339,
		Items = {
			{ 93732677127729, "3E7A52" }, -- cabello verde
			{ 136355631730178 }, -- bota izquierda
			{ 79108413144055 }, -- bota derecha
			{ 9441891486, "C4E8D0" }, -- vestido menta
			{ 16571522137, nil, Push = -0.45 }, -- capa verde
			{ 127364125767357, nil, Scale = 1.12 }, -- corona dorada
		},
	},
}

-- AssetTypeId del catálogo -> tipo de accesorio y si es ropa en capas.
-- Con un tipo equivocado la pieza no carga y Roblox no avisa.
local TYPES = {
	[8] = { Enum.AccessoryType.Hat, false },
	[41] = { Enum.AccessoryType.Hair, false },
	[42] = { Enum.AccessoryType.Face, false },
	[43] = { Enum.AccessoryType.Neck, false },
	[44] = { Enum.AccessoryType.Shoulder, false },
	[45] = { Enum.AccessoryType.Front, false },
	[46] = { Enum.AccessoryType.Back, false },
	[47] = { Enum.AccessoryType.Waist, false },
	[64] = { Enum.AccessoryType.TShirt, true },
	[65] = { Enum.AccessoryType.Shirt, true },
	[66] = { Enum.AccessoryType.Pants, true },
	[67] = { Enum.AccessoryType.Jacket, true },
	[68] = { Enum.AccessoryType.Sweater, true },
	[69] = { Enum.AccessoryType.Shorts, true },
	[70] = { Enum.AccessoryType.LeftShoe, true },
	[71] = { Enum.AccessoryType.RightShoe, true },
	[72] = { Enum.AccessoryType.DressSkirt, true },
}

local typeCache = {}
local function typeOf(assetId)
	if not typeCache[assetId] then
		typeCache[assetId] = MarketplaceService:GetProductInfo(assetId).AssetTypeId
	end
	return TYPES[typeCache[assetId]]
end

local function tint(handle, hex)
	local color = Color3.fromHex(hex)
	local surface = handle:FindFirstChildOfClass("SurfaceAppearance")
	local mesh = handle:FindFirstChildOfClass("SpecialMesh")
	if surface then
		surface.Color = color
	elseif handle:IsA("MeshPart") and handle.TextureID ~= "" then
		local created = Instance.new("SurfaceAppearance")
		created.ColorMap = handle.TextureID
		created.Color = color
		created.Parent = handle
	elseif mesh then
		mesh.VertexColor = Vector3.new(color.R, color.G, color.B)
	else
		handle.Color = color
	end
end

local function build(recipe, x, groundY, z, parent)
	local warnings = {}
	local description = workspace[recipe.Base].Humanoid.HumanoidDescription:Clone()
	for _, child in description:GetChildren() do
		if child:IsA("AccessoryDescription") then
			child:Destroy()
		end
	end
	description.Shirt, description.Pants, description.GraphicTShirt = 0, 0, 0
	description.Head = recipe.Head
	description.WidthScale *= recipe.Width or 1
	description.DepthScale *= recipe.Width or 1
	for _, part in { "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" } do
		description[part .. "Color"] = Color3.fromHex(recipe.Skin)
	end

	local accessories = {}
	for order, item in recipe.Items do
		local info = typeOf(item[1])
		if info then
			local entry = { AssetId = item[1], AccessoryType = info[1], IsLayered = info[2] }
			if info[2] then
				entry.Order = order
			else
				entry.Scale = item.Scale and Vector3.one * item.Scale
				if item.Lift or item.Push or item.Side then
					entry.Position = Vector3.new(item.Side or 0, item.Lift or 0, -(item.Push or 0))
				end
			end
			table.insert(accessories, entry)
		end
	end
	description:SetAccessories(accessories, true)

	local model = Players:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R15)
	local root, humanoid = model.HumanoidRootPart, model.Humanoid
	model.Name = "NPC_" .. recipe.Name
	root.Anchored = true
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	-- Con el escalado automático, Roblox recalcula HipHeight cerca de 0 al colocar o clonar el modelo y el NPC se hunde.
	local hipHeight = humanoid.HipHeight
	humanoid.AutomaticScalingEnabled = false
	humanoid.HipHeight = hipHeight
	model:PivotTo(CFrame.new(x, groundY + hipHeight + root.Size.Y / 2, z))

	local pool = {}
	for _, child in model:GetChildren() do
		if child:IsA("Accessory") then
			pool[child.AccessoryType] = pool[child.AccessoryType] or {}
			table.insert(pool[child.AccessoryType], child)
		end
	end
	local pieces = {}
	for _, item in recipe.Items do
		local info = typeOf(item[1])
		local accessory = info and pool[info[1]] and table.remove(pool[info[1]], 1)
		if accessory then
			accessory:SetAttribute("AssetId", tostring(item[1]))
			if item[2] then
				accessory:SetAttribute("Tinte", item[2])
				tint(accessory.Handle, item[2])
			end
		else
			table.insert(warnings, "no cargó " .. item[1])
		end
		table.insert(pieces, item[1] .. (item[2] and ("#" .. item[2]) or ""))
	end

	local nameParts = string.split(recipe.Name, "_")
	model:SetAttribute("Personaje", nameParts[1])
	model:SetAttribute("Atuendo", nameParts[2])
	model:SetAttribute("Cabeza", tostring(recipe.Head))
	model:SetAttribute("Piezas", table.concat(pieces, "; "))

	local previous = parent:FindFirstChild(model.Name)
	if previous then
		previous:Destroy()
	end
	model.Parent = parent
	return warnings
end

-- Muestra: seis modelos por tarima, sobre Workspace.NPC_place. El tope de las tarimas está en Y = 82.2 y cada
-- fila usa el Z de su TarimaMuestra_N.
-- La muestra se movió 140 studs al norte para dejar sitio a la cordillera.
local ROWS = { -216, -200, -232, -248, -264, -280, -296, -312 }
local report = {}
for index, recipe in RECIPES do
	if #ONLY > 0 and not table.find(ONLY, recipe.Name) then
		continue
	end
	local column, row = (index - 1) % 6, (index - 1) // 6 + 1
	local ok, result =
		pcall(build, recipe, 349 + column * 7.2, 82.2, ROWS[row], workspace.NPC_Modelos)
	table.insert(
		report,
		recipe.Name .. ": " .. (ok and "ok " .. table.concat(result, ", ") or tostring(result))
	)
end
return table.concat(report, "\n")
