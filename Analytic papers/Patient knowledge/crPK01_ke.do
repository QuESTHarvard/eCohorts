
* KENYA
	u "$ke_data_final/eco_KE_Complete.dta", clear
	numlabel, add
	* 1)Symptoms or history not discussed
	* 2) Non compliance/aherence / incomplete referrals
	* 3) Self directed care (visits not for routine ANC, total nb different facilities)
	
* 1) Chronic illness and current medicines
		egen chronicmed=rowmax(m1_202a m1_202b m1_202c m1_202d m1_202e m1_204)
		egen dchronicmed=rowmax(m1_718 m1_719 m1_720 m1_721 m1_722 m1_723)
	
* 1) Danger signs experienced  - discussed or not
	egen m1_anydanger=rowmax(m1_814a-m1_814h)
	recode m1_815_0 (1=0) (0=1), gen(m1_dangerdisc)
		replace m1_dangerdisc=0 if m1_815_other== ///
			"Never informed the care provider" | ///
		m1_815_other=="Didn't discuss because it happened twice only."
	
	forval i=1/10 {
		egen m2_anydanger`i'=rowmax(m2_203a_r`i' m2_203b_r`i' m2_203c_r`i' /// 
				m2_203d_r`i' m2_203e_r`i' m2_203f_r`i' m2_203g_r`i' m2_203h_r`i' )
		recode m2_507_1_r`i' (1=0) (0=1), gen(m2_dangerdisc`i')
		replace m2_dangerdisc`i' =0 if m2_301_r1==0 & m2_anydanger`i'==1 
				// not discussed if no new ANC visits
			}
	egen anydanger=rowmax(m1_anydanger m2_anydanger*)
	egen anydisc=rowmax(m1_dangerdisc m2_dangerdisc*)
	
* 1) Discussed previous pregnancies
	gen multigrav= m1_1001 >1 & m1_1001<.
	gen discpreg= m1_1011a if multigr==1
	
* 1) Discussed previous obstetric complications
	gen stillb= m1_1002-m1_1003
	recode stillb 1/4=1
	egen comp=rowmax(stillb m1_1004 m1_1005 m1_1007 m1_1010)
	egen disccomp=rowmax(m1_1011b m1_1011c m1_1011d m1_1011e m1_1011f)
