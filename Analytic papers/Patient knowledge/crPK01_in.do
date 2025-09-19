* INDIA
	u "$in_data_final/eco_IN_Complete.dta", clear
	numlabel, add
	* 1)Symptoms or history not discussed
	* 2) Non compliance/aherence / incomplete referrals
	* 3) Self directed care (visits not for routine ANC, total nb different facilities)

* 1) Chronic illness and current medicines
		egen chronicmed=rowmax(m1_202a m1_202b m1_202c m1_202d m1_202e m1_204)
		egen dchronicmed=rowmax(m1_718 m1_719 m1_720 m1_721 m1_722 m1_723)
		
* 1) Danger signs experienced so far - discussed or not
		egen m1_anydanger=rowmax(m1_814a-m1_814h)
		foreach var in m1_815a_0_in m1_815b_0_in m1_815c_0_in m1_815d_0_in ///
			m1_815e_0_in m1_815f_0_in m1_815g_0_in m1_815h_0_in {
			recode `var' (1=0) (0=1), g(d`var')	
			}
	
		egen m1_dangerdisc=rowmax(dm1_815a_0_in dm1_815b_0_in dm1_815c_0_in dm1_815d_0_in ///
			dm1_815e_0_in dm1_815f_0_in dm1_815g_0_in dm1_815h_0_in)	
			
		forval i=1/10 {
			egen m2_anydanger`i'=rowmax(m2_203a_r`i' m2_203b_r`i' m2_203c_r`i' /// 
					m2_203d_r`i' m2_203e_r`i' m2_203f_r`i' m2_203g_r`i' m2_203h_r`i' )
			}
		forval i=1/10 {		
				recode m2_507_1_r`i' (1=0) (0=1), g(m2_dangerdisc`i')	// discussed
				replace  m2_dangerdisc`i'= 0 if m2_301_r`i'==0 & m2_anydanger`i'==1 // had no visit
			}
			
		egen anydanger=rowmax(m1_anydanger m2_anydanger*)
		egen anydisc=rowmax(m1_dangerdisc m2_dangerdisc*)
		
* 1) Discussed previous obstetric complications
	gen stillb= m1_1002-m1_1003
	recode stillb 1/4=1
	egen comp=rowmax(stillb m1_1004 m1_1005 m1_1007 m1_1010)
	egen disccomp=rowmax(m1_1011b m1_1011c m1_1011d m1_1011e m1_1011f)
