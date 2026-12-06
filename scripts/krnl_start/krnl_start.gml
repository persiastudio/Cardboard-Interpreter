												/*
|_-¨-_-¨-_-¨-_|Boxy Kernel 2.1 - Macro-Driven Kernel + Well-Combed Structure (MDK)|_-¨-_-¨-_-¨-_-¨|
___________________________________________________________________________________________________
|	O Kernel anterior (Boxy 1.5 - Global-Driven Kernel, GDK), como dito no próprio nome,		  |
|	fazia uso intensivo de globais para controlar toda a estrutura do sistema. Era estável,		  |
|	mas tinha 4 problemas:																		  |
|	1. Códigos externos ficavam muito grandes. Internamente era bem arrumado, mas no resto		  |
|	dos objetos, as referências ficavam gigantescas;											  |
|	2. A organização por categoria acontecia somente via comentários;							  |
|	3. Dependia de vários controladores externos para dividir funções (diga-se de passagem,		  |
|	com mais centenas de globais espalhadas);													  |
|	4. Era limitado e pouco escalável. Algumas funções exigiriam códigos imensos e mais			  |
|	controladores para funcionarem da mesma forma (ou até pior).								  |
|																								  |
|	O MDK resolve esses problemas passando categorias inteiras de globais para structs locais	  |
|	dentro do próprio kernel. Como solução definitiva para reduzir os códigos, todas as			  |
|	variáveis foram referenciadas em macros curtas de 7 letras. Ao invés de termos que digitar	  |
|	"krnl.ui.thm.ViTREO.alpha", a gente coloca "ViTREOA"! Agora, qualquer objeto tem acesso sem	  |
|	precisar que o Kernel seja feito inteiramente de globais. O kernel passou a ser monolítico,   |
|	eliminando totalmente a necessidade de vários objetos para dividir tarefas.					  |
|																								  |
|		  Escalável, rápido, eficiente, limpo e bem penteado. Bem-vindo à era WCS!				  |
|___________________________________________|Disclaimer|__________________________________________|
|		  Atenção a quem ler! 85% do sistema operacional foi hard-codado por mim.				  |
|	Este projeto será open-source, então quero que vocês acreditem que eu dei o meu melhor		  |
|	por isso. Poucas partes tiveram uso de IA, das quais foram especialmente códigos muito		  |
|	avançados (Shaders, estrutura da Cb e DLLs em C++, linguagem da qual eu não tenho nenhuma	  |
|	experiência). Além disso, em alguns códigos muito grandes, a IA deu uma ajuda na automação	  |
|	dessas tarefas. Sei que isso irrita muita gente, mas parte do conceito de dar o melhor, é	  |
|	usar todos os recursos disponíveis para atingir o seu objetivo! Agradeço de antemão a		  |
|											paciência.											  |
|																								  |
|						-Gabriel Barki, TinyBox OS Creator & Developer.							  |
|¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨¨|
												*/

function krnl_start()
{
	/*----------------------------------------->|Versão|<-----------------------------------------*/
	#macro VerFull "Build 1"
	#macro V_Major 1
	#macro V_Minor 00
	#macro VerUpdt 0
	#macro V_Build 0001
	#macro VerChnl "Beta"
	
	
	/*----------------------------------------->|Idioma|<-----------------------------------------*/
	language											= 
	{
		ID	 : 0										, //Idioma: Index
		short: ""										, //Idioma: Nome Curto
		full : ""										, //Idioma: Nome Completo
		cef  : ""										, //Idioma: Chromium Embeddded Framework
	}
	
	/*---------------------------->|Configurações gerais do sistema|<-----------------------------*/
	settings											= 
	{
		storage				 : 2						, //Storage Mode | 0 = SATA HDD, 1 = SATA SSD, 2 = NVMe SSD
		logged_user			 : 0						, //Usuário logado
		enable_debug_mode	 : 0						, //Ativar Debug Mode
		
		page				 : 0						, //Página de settings do sistema (post-install)
		enable_sett_page_save: 1						, //Habilitar salvamento de última página aberta
		
		audio_gain			 : 1.00						, //Áudio: Ganho
		show_top_menu		 : 1						, //Mostra ou não o menu superior
		show_build_channel	 : 1						,
		high_performance_mode: 0						, //High Performance Mode (Unlock framerate to 1000 FPS)
		
		screen											: //Tela
		{
			width			 : 1024						, //Resolução: Largura
			height			 : 0768						, //Resolução: Altura
			framerate		 : 0120						, //Framerate
		}
	}
	
	/*-------------------------------------->|Data e Hora|<---------------------------------------*/
	time												=
	{
		day			: 15								, //Data: Dia
		month		: 08								, //Data: Mês
		year		: 2024								, //Data: Ano
		week		: "Qui"								, //Data: Dia da semana (abreviado)
		
		hour		: 22								, //Hora
		minute		: 00								, //Hora: Minutos
		second		: 00								, //Hora: Segundos
		
		date_format	: 0									, //Data: Formato | 0 = dd/MM/YYYY, 1 = MM/dd/YYYY, 2 = YYYY/MM/dd, 3 = YYYY/dd/MM
		date_show_wk: 1									, //Mostrar ou não o dia da semana
		date_concat	: "15/08/2024"						, //Data: Concatenação
		hour_concat : "22:00:00"						, //Hora: Concatenação
	}
	
	/*---------------------->|Shell - Gerenciamento de Estados do sistema|<-----------------------*/
	shell												= 
	{
		install_step	: 0								, //Passo da instalação
		latch			: 0								, //Caso 1, as setas do teclado também controlam os menus laterais
		interface_open	: 0								, //Verifica se há um menu aberto. Caso esteja, não exibe o rubber band selection
		box_shelf_open	: 0								, //Box Shelf é o "Menu Iniciar" do TinyBox OS. Indica se está aberto.
		warning_open	: 0								, //Indica se um aviso está aberto
		mouse_colliding	: 0								, //Verifica se o mouse está em cima de um obj da interface. Caso esteja, não exibe o rubber band selection
		clickable		: 0								, //Verifica se há um objeto clickável, caso haja, o mouse muda de cor
		blocking		: 0								, //Bloqueio da tela com menus abertos
		restart			: 0								, //Checa se o sistema será reiniciado (Install Step 7/Geral)
		current_box		: 0								, //Index da box aberta
		col_picker_phase: 0								, //Antigo global.theme_psh
		theme_switch	: 0								, //Troca entre Nativo (0) e Custom (1)
		update_picture	: 0								, //Atualizar avatar do usuário
		update_themes	: 0								, //Atualizar temas
		update_setup	: 0								, //Atualizar páginas no setup e settings
	}
	
	/*---------------------------------------->|Usuários|<----------------------------------------*/
	user = 
	{
		ready		: array_create(5, 0)				, //Usuário: Instalação Concluída
		name		: array_create(5,"")				, //Nome de Usuário
		pw_on		: array_create(5, 0)				, //Senha ativa
		pw			: array_create(5,"")				, //Senha (criptografada)
		path		: array_create(5,"")				, //Caminho de instalação
		pic			: array_create(5,
		spr_tb_nousr_pic)								, //Avatar
			
		latch		: array_create(5, 0)				, //Latch Button (Por usuário)
		app_count	: array_create(5,12)				, //Contagem de Apps instalados (Por usuário)
			
		thm_grp		: array_create(5, 0)				, //Grupo do tema aplicado
		thm_id		: array_create(5, 0)				, //ID do tema aplicado
		wpp_grp		: array_create(5, 1)				, //Grupo do Wallpaper
		wpp_id		: array_create(5, 1)				, //ID do Wallpaper
		patt		: array_create(5, 0)				, //Pattern
	}
	
	/*-------------------------------->|TinyVault (Criptografia)|<--------------------------------*/
	tinyvault											= //TinyVault: Senhas e Criptografia
	{
		tokgen_prog: 0									, //Token Generation Progress	
		tokgen_user: 0									, //Usuário sendo processado no momento
		tokgen_done: 0									, //Checa se acabou a geração de Token
		hash	   : ""									, //Password Hashing
	}
	
	/*------------------------------------->|User Interface|<-------------------------------------*/
	ui													= //Interface
	{
		thm												: //Temas
		{
			//Grupo
			grp_id	 : 0								, //ID do grupo
			grp_name : "Retro"							, //Nome do grupo
			grp_type : 0								, //Group Type | 0 = built-in, 1 = custom
			
			//Index e Dados
			ID		 : 0								, //ID do tema
			name	 : "1st Concept"					, //Nome do tema
			
			//Cores do tema
			primary	 : #FF6A00							, //Cor primária
			secondary: #1C1500							, //Cor secundária
			highlight: #8E4000							, //Cor de destaque
			text	 : #FF6A00							, //Cor dos textos
			outline	 : #000000							, //Cor do contorno dos textos
			
			//Gradiente (Apenas Glossy)
			border_L : #FF6A00							, //Gradiente: Borda (Claro)
			border_D : #1C1500							, //Gradiente: Borda (Escuro)
			inner_L	 : #FF6A00							, //Gradiente: Interior (Claro)
			inner_D	 : #1C1500							, //Gradiente: Interior (Escuro)
			
			//Customização ViTREO
			ViTREO:
			{
				is	 : 0								, //Indica se o tema é ou não ViTREO
				tint : 1.00								, //Intensidade da colorização do ViTREO
				alpha: 1.00								, //Transparência
			}
		},
		
		wpp												: //Wallpapers
		{
			//Grupo
			grp_id	: 0									, //ID do grupo
			
			//Index e Dados
			ID		: 0									, //ID do Wallpaper
			image   : wpp_solid_colour					, //Imagem que leva até ele
			
			//Metadados
			name	: "Solid Color"						, //Nome do Wallpaper
			res		: "1408 x 768"						, //Resolução do Wallpaper
			group	: "Solid Color"						, //Grupo do Wallpaper
			path	: "[Built-in]"						, //Caminho do Wallpaper
			author	: "Persia Studio"					, //Autor
			date	: "19/08/2024 | 06:36:40"			, //Data de criação
			
			stretch	: 1									, //Esticar ou centralizar o Wallpaper
		},
		
		patt											: //Patterns
		{
			ID	: 0										, //ID do Pattern
			name: ""									, //Nome do Pattern
		},
	}
	
	/*----------------------------------->|Basement (Desktop)|<-----------------------------------*/
	basement											= //Basement (Desktop do TBOS)
	{
		page		: 0									, //Basement: Page
		
		left		: 0									, //Basement Area: Início da área desenhável horizontal
		right		: 0									, //Basement Area: Início da área desenhável vertical
		top			: 0									, //Basement Area: Fim da área desenhável horizontal
		bottom		: 0									, //Basement Area: Fim da área desenhável vertical
		width		: 0									, //Basement Area: Área total desenhável horizontal
		height		: 0									, //Basement Area: Área total desenhável vertical
		
		cell_width	: 108								, //Basement Grid: Largura das células dos ícones
		cell_height	: 120								, //Basement Grid: Altura das células dos ícones
		margin		: 16								, //Basement Grid: Margem
		ico_offset_x: 22								, //Basement Grid: Offset X do ícone dentro da célula
		ico_offset_y: 12								, //Basement Grid: Offset Y do ícone dentro da célula
	}
	
	/*------------------------------------->|Boxing System|<--------------------------------------*/
	box													= //TinyBox Boxing System
	{
		content	: array_create(13, 0)	, //ID do app na Box (0 = vazio, 1 = Basement)
		name	: array_create(13,"")	, //Nome do app aberto na Box
		status  : array_create(13, 0)	, //Essa box está vazia (0), em segundo plano (1) ou aberta (2)?
	}
	
	//Modifica a box 0 pra virar o Basement		
	box.content[0] = 1									; //1 = Basement
	box.name[0]	   = krnl_text(2,0)						; //Basement (de acordo com a língua)
	box.status[0]  = 2									; //Aberta por padrão
	
	/*---------------------------------------->|Cardboard|<---------------------------------------*/
	cardboard											=
	{
		assume			: 0								,
		assume_command	: ""							,
		assume_id_on	: 0								,
		assume_id		: undefined						,
	}
		
	
	/*--------------------------------------->|Temporárias|<--------------------------------------*/
	temp												= //Variáveis Temporárias
	{
		selected_user	: 0								, //Usuário selecionado
		selected_wppr	: 0								, //Wallpaper selecionado
		sel_wppr_grp_id	: 0								, //ID do grupo de Wallpapers selecionado
		selected_pattern: 0								, //Pattern selecionado
		selected_res	: 0								, //ID da resolução selecionada
		sel_asp_ratio	: 0								, //Aspect Ratio selecionado
		selected_refrate: 9								, //Refresh Rate selecionado
		pattern_page	: 0								, //Página de patterns
		pattern_ctxt_sel: 0								, //Qual pattern foi selecionado
		
		user											: //Usuário (temporário)
		{
			name :		 array_create(5,"")				, //Nome de Usuário (temporário)
			pw_on:		 array_create(5,0)				, //Ativar senha (temporária)
			pw:			 array_create(5,"")				, //Senha (temporária)
			path:		 array_create(5,"")				, //Caminho de instalação (temporário)
			pic_changed: array_create(5,0)				, //Foto do User mudou?
			pic: array_create(5,spr_tb_usr_defaultpic)	, //Foto do User (temporária)
		}
	}
	
	/*--------------------------------------->|Debugging|<----------------------------------------*/
	debug												= //Debug e Console
	{
		on	: array_create(33,0 )						, //Ativar Debug Mode
		name: array_create(33,"")						, //Value Name
		val	: array_create(33   )						, //Define valores de Debug
		ccol: array_create(33   )						, //Custom Color
		fast: ""										, //Debug rápido
	}
	
	/*---------------------------------->|TinyCEF (Navegador)|<-----------------------------------*/
	tinycef = 
	{
		homepage: "www.google.com"						, //TinyCEF: Homepage
		spawn_y	: 0										, //TinyCEF: Altura onde o CEF começa a renderizar
		height	: 0										, //TinyCEF: Altura calculada do CEF
	}
	
	/*----------------------------------------->|DLLs|<--------------------------------------------*/
	dll = 
	{
		mdata_reader: "MdR.dll"							, //Metadata Reader DLL
		tinycef		: "TinyCEF.dll"						, //TinyCEF DLL
		tinyroll	: "TinyROLL.dll"					, //TinyROLL DLL
		tinyvault	: "TinyVault.dll"					, //TinyVAULT DLL
	}
	
	/*-------------------------------->|TinyROLL (Video Player)|<----------------------------------*/
	tinyroll = 
	{
		//Info
		version		: "V1.00"							, //TinyROLL: Current Version
		
		//Command
		play		: 0									, //TinyROLL: Play command
		pause		: 0									, //TinyROLL: Pause command
		stop		: 0									, //TinyROLL: Stop command
		rewind		: 0									, //TinyROLL: Rewind command
		forward		: 0									, //TinyROLL: Fast Forward command
		
		//Config
		rf_amount	: 10								, //TinyROLL: Rewind/Forward amount in seconds
		fullscreen	: 0									, //TinyROLL: Fullscreen
		loop		: 0									, //TinyROLL: Enable Loop
		anisotropic : 1									, //TinyROLL: Anisotropic Filtering
		volume		: 1									, //TinyROLL: Volume
		
		//Status
		video_path	: ""								, //TinyROLL: Current Video Path
		video_name	: ""								, //TinyROLL: Video Name
		video_size	: 0									, //TinyROLL: Total video size (in MB/GB)
		status		: 0									, //TinyROLL: Video status
		cur_position: 0									, //TinyROLL: Current video position (in time)
		total_time	: 0									, //TinyROLL: Total video length (in time)
	}
	
	/*-------------------------------->|TinyECHO (Audio Recorder)|<----------------------------------*/
	tinyecho =
	{													  //[!] = Não mexer
		//Info
		version			: "V0.01 [Alpha]"				, //TinyECHO: Current Version
		
		//Status
		recording		: 0								, //Is recording or not
		paused			: 0								, //Wether it's paused or not
		pending_save	: 0								, //True if has something to save
		total_duration	: 0								, //Audio total length (data size / bitrate)
		data_size		: 0								, //Tamanho dos dados gerados pelo async_load
		save_name		: ""							, //Filename
		last_file		: ""							, //Last recorded file
		
		//Engine
		queue_id		: -1							, //Channel index returned by audio_start_recording
		buffer			: -1							, //Stores the audio buffer while recording
		playback		: -1							, //Stores recorded data to playback
		
		//Config
		sample_rate		: 16000							, //[!]TinyECHO: Sample Rate
		channels		: 1								, //[!]TinyECHO: Audio Channels
		bit_depth		: 16							, //[!]TinyECHO: Bit Depth 
	}
	
	krnl_fast_return()									; //Define as Macros do MDK
	app_register()										; //Registra Apps
}