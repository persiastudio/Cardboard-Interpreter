function krnl_fast_return()
{
	/*----------------------------------->|Fast Return System|<-----------------------------------*/
	
	//Language
	#macro Lang_ID krnl.language.ID
	#macro LngShrt krnl.language.short
	#macro LngFull krnl.language.full
	#macro LangCEF krnl.language.cef
	
	//Settings
	#macro Storage krnl.settings.storage
	#macro LgdUser krnl.settings.logged_user
	#macro DebugEn krnl.settings.enable_debug_mode
	#macro SetPage krnl.settings.page
	#macro StPgSav krnl.settings.enable_sett_page_save
	#macro AudGain krnl.settings.audio_gain
	#macro ShTopMn krnl.settings.show_top_menu
	#macro ShBldCh krnl.settings.show_build_channel
	#macro HiPMode krnl.settings.high_performance_mode
	#macro ScrnWid krnl.settings.screen.width
	#macro ScrnHgt krnl.settings.screen.height
	#macro Frmrate krnl.settings.screen.framerate
	
	//Time
	#macro TimeDay krnl.time.day
	#macro TmMonth krnl.time.month
	#macro Tm_Year krnl.time.year
	#macro Tm_Week krnl.time.week
	#macro Tm_Hour krnl.time.hour
	#macro TMinute krnl.time.minute
	#macro TSecond krnl.time.second
	#macro TmDateC krnl.time.date_concat
	#macro TmHourC krnl.time.hour_concat
	#macro TmDateF krnl.time.date_format
	#macro TmShWkD krnl.time.date_show_wk
	
	//Shell
	#macro InsStep krnl.shell.install_step
	#macro ShLatch krnl.shell.latch
	#macro ShIfOpn krnl.shell.interface_open
	#macro BxShelf krnl.shell.box_shelf_open
	#macro ShWrnOp krnl.shell.warning_open
	#macro ShMsCol krnl.shell.mouse_colliding
	#macro ShClick krnl.shell.clickable
	#macro ShBlock krnl.shell.blocking
	#macro Restart krnl.shell.restart
	#macro CurrBox krnl.shell.current_box
	#macro ColPicP krnl.shell.col_picker_phase
	#macro ShThmSw krnl.shell.theme_switch
	#macro SUpdPic krnl.shell.update_picture
	#macro SUpdThm krnl.shell.update_themes
	#macro SUpdSet krnl.shell.update_setup
	
	//User
	#macro UserRdy krnl.user.ready
	#macro UsrName krnl.user.name
	#macro UsrPwOn krnl.user.pw_on
	#macro UsrPwrd krnl.user.pw
	#macro UsrPath krnl.user.path
	#macro UserPic krnl.user.pic
	#macro U_Latch krnl.user.latch
	#macro UAppCnt krnl.user.app_count
	#macro UThmGrp krnl.user.thm_grp
	#macro UsrThID krnl.user.thm_id
	#macro UWppGrp krnl.user.wpp_grp
	#macro U_WppID krnl.user.wpp_id
	#macro UsrPatt krnl.user.patt
	
	//TinyVault
	#macro TGnProg krnl.tinyvault.tokgen_prog
	#macro TGnUser krnl.tinyvault.tokgen_user
	#macro TGnDone krnl.tinyvault.tokgen_done
	#macro TGnDict "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ!@#$%^&*()-_=+[]{}|;:,.<>?/"
	#macro VltHash krnl.tinyvault.hash
	
	//UI
	#macro ThmGrID krnl.ui.thm.grp_id
	#macro ThmGrNm krnl.ui.thm.grp_name
	#macro ThmGrTp krnl.ui.thm.grp_type
	#macro UIThmID krnl.ui.thm.ID
	#macro ThmName krnl.ui.thm.name
	#macro Primary krnl.ui.thm.primary
	#macro Secndry krnl.ui.thm.secondary
	#macro Hilight krnl.ui.thm.highlight
	#macro TextCol krnl.ui.thm.text
	#macro Outline krnl.ui.thm.outline
	#macro BorderL krnl.ui.thm.border_L
	#macro BorderD krnl.ui.thm.border_D
	#macro Inner_L krnl.ui.thm.inner_L
	#macro Inner_D krnl.ui.thm.inner_D
	#macro ThmIsVt krnl.ui.thm.ViTREO.is
	#macro ViTREOT krnl.ui.thm.ViTREO.tint
	#macro ViTREOA krnl.ui.thm.ViTREO.alpha
	#macro WppGrID krnl.ui.wpp.grp_id
	#macro WppGrNm krnl.ui.wpp.group
	#macro UIWppID krnl.ui.wpp.ID
	#macro Wpp_Img krnl.ui.wpp.image
	#macro WppName krnl.ui.wpp.name
	#macro Wpp_Res krnl.ui.wpp.res
	#macro WppPath krnl.ui.wpp.path
	#macro WppAuth krnl.ui.wpp.author
	#macro WppDate krnl.ui.wpp.date
	#macro Stretch krnl.ui.wpp.stretch
	#macro Patt_ID krnl.ui.patt.ID
	#macro PatName krnl.ui.patt.name
	
	//Basement
	#macro BsmPage krnl.basement.page
	#macro BsmLeft krnl.basement.left
	#macro BsRight krnl.basement.right
	#macro BsmtTop krnl.basement.top
	#macro BBottom krnl.basement.bottom
	#macro BsWidth krnl.basement.width
	#macro BHeight krnl.basement.height
	#macro BCelWid krnl.basement.cell_width
	#macro BCelHgt krnl.basement.cell_height
	#macro BMargin krnl.basement.margin
	#macro IcoOfsX krnl.basement.ico_offset_x
	#macro IcoOfsY krnl.basement.ico_offset_y
	
	//Boxes
	#macro BoxCont krnl.box.content
	#macro BoxName krnl.box.name
	#macro BoxStts krnl.box.status
	
	//Temp
	#macro TSelUsr krnl.temp.selected_user
	#macro TSelWpp krnl.temp.selected_wppr
	#macro TSWGrID krnl.temp.sel_wppr_grp_id
	#macro TSelPat krnl.temp.selected_pattern
	#macro TPatPag krnl.temp.pattern_page
	#macro TPatCtx krnl.temp.pattern_ctxt_sel
	#macro TSelRes krnl.temp.selected_res
	#macro TSelAsp krnl.temp.sel_asp_ratio
	#macro TSelRef krnl.temp.selected_refrate
	#macro TUserNm krnl.temp.user.name
	#macro TUsrPOn krnl.temp.user.pw_on
	#macro TUserPw krnl.temp.user.pw
	#macro TUsPath krnl.temp.user.path
	#macro TUPicCh krnl.temp.user.pic_changed
	#macro TUsrPic krnl.temp.user.pic
	
	//Debug
	#macro DbValOn krnl.debug.on
	#macro DbgName krnl.debug.name
	#macro DbgCont krnl.debug.val
	#macro DbgCCol krnl.debug.ccol
	#macro DbgFast krnl.debug.fast
	
	/*		----	----	----	---- DB/Forklift ----	----	----	----	*/
	
	//Database
	#macro dbT db.theme
	#macro dbW db.wallppr
	#macro dbA db.app
	
	//Forklift
	#macro FLID	   global.flid
	#macro BmLayer forklift.bmt_layer
	#macro WidgLyr BmLayer[148]
	#macro WarnLyr BmLayer[149]
	#macro BoxLMin 3
	#macro BoxLMax 146
	
	//DLLs
	#macro TCEFDLL krnl.dll.tinycef
	#macro MdRdDLL krnl.dll.mdata_reader
	#macro TROLDLL krnl.dll.tinyroll
	#macro TVLTDLL krnl.dll.tinyvault
	
	
	/*		----	----	----	----	Apps	----	----	----	----	*/
	
	//TinyCEF
	#macro TCEFHpg krnl.tinycef.homepage
	#macro TCEFSpY krnl.tinycef.spawn_y
	#macro TCEFHgt krnl.tinycef.height
	
	//TinyROLL
	#macro TROLL_INF_TRVer krnl.tinyroll.version
	
	#macro TROLL_CMD_VPlay krnl.tinyroll.play
	#macro TROLL_CMD_Pause krnl.tinyroll.pause
	#macro TROLL_CMD_VStop krnl.tinyroll.stop
	#macro TROLL_CMD_Rewnd krnl.tinyroll.rewind
	#macro TROLL_CMD_FFwrd krnl.tinyroll.forward
	
	#macro TROLL_CFG_RFAmt krnl.tinyroll.rf_amount
	#macro TROLL_CFG_FScrn krnl.tinyroll.fullscreen
	#macro TROLL_CFG_VLoop krnl.tinyroll.loop
	#macro TROLL_CFG_Aniso krnl.tinyroll.anisotropic
	#macro TROLL_CFG_AuVol krnl.tinyroll.volume
	
	#macro TROLL_STT_VPath krnl.tinyroll.video_path
	#macro TROLL_STT_VName krnl.tinyroll.video_name
	#macro TROLL_STT_VSize krnl.tinyroll.video_size
	#macro TROLL_STT_Stats krnl.tinyroll.status
	#macro TROLL_STT_CrPos krnl.tinyroll.cur_position
	#macro TROLL_STT_TTime krnl.tinyroll.total_time
	
	//TinyECHO
	#macro TECHO_INF_TEVer krnl.tinyecho.version
	
	#macro TECHO_STT_Recrd krnl.tinyecho.recording
	#macro TECHO_STT_Pausd krnl.tinyecho.paused
	#macro TECHO_STT_PndSv krnl.tinyecho.pending_save
	#macro TECHO_STT_TtDur krnl.tinyecho.total_duration
	#macro TECHO_STT_DSize krnl.tinyecho.data_size
	#macro TECHO_STT_SName krnl.tinyecho.save_name
	#macro TECHO_STT_LstFl krnl.tinyecho.last_file
	
	#macro TECHO_ENG_Queue krnl.tinyecho.queue_id
	#macro TECHO_ENG_Buffr krnl.tinyecho.buffer
	#macro TECHO_ENG_Pback krnl.tinyecho.playback
	
	#macro TECHO_CFG_SRate krnl.tinyecho.sample_rate
	#macro TECHO_CFG_Chnls krnl.tinyecho.channels
	#macro TECHO_CFG_BtDep krnl.tinyecho.bit_depth
}