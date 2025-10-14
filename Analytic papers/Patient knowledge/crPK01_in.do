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

* 1) Had info on your when you delivered
	 tab m3_501 // delivered in facility N=808
	 
	 egen delinfo=rowmax(m3_602a m3_602b) 
	 
* 1) Infant danger signs experienced  - discussed or not
	egen m4_anydanger=rowmax(m4_baby1_diarrhea m4_baby1_fever m4_baby1_lowtemp ///
				m4_baby1_illness m4_baby1_troublebreath m4_baby1_chestprob ///
				m4_baby1_troublefeed m4_baby1_convulsions m4_baby1_jaundice m4_baby1_yellowpalms)
	
	foreach var in m4_603_a_0 m4_603_b_0 m4_603_c_0 m4_603_d_0 m4_603_e_0 ///
				m4_603_f_0 m4_603_g_0 m4_603_h_0 m4_603_i_0 m4_603_j_0 {
			recode `var' (1=0) (0=1), g(d`var')	
			}
		egen m4_dangerdisc=rowmax(dm4_603_a_0 dm4_603_b_0 dm4_603_c_0 dm4_603_d_0 ///
			dm4_603_e_0 dm4_603_f_0 dm4_603_g_0 dm4_603_h_0 dm4_603_i_0 dm4_603_j_0)	
			
			
*2) Adherence 
	tab anc1ifa
	gen takingifa= m2_603_r1  
	
	gen refult = m1_724i if  m2_202_r1==1 // told to get ultrasound at m1 and completed m2
	gen m2refult= m2_501f_r1 
		replace m2refult =. if refult!=1
		replace m2refult = 0 if  (m2_301_r1==0 & refult==1) // no new visit
		tab refult
		tab m2refult
		
	egen refhosp = rowmax(m1_724c m1_724e) if  m2_202_r1==1  // told to go to hosp for ANC at m1 and completed m2
		
	foreach v in m2_303a_r1 m2_303b_r1 m2_303c_r1 m2_303d_r1 m2_303e_r1 {
		recode `v' 1/2=0 3/5=1 6=0 7/8=1 31/33=0 34=1, g(hosp`v')
		}
	egen m2refhosp=rowmax(hosp*)
		replace m2refhosp = 0 if  m2_301_r1==0
		replace m2refhosp =. if refhosp!=1
		
	tab1 refhosp m2refhosp
	
	gen refblo = m1_724g if  m2_202_r1==1 // told to get a blood test at m1 and completed m2
	egen m2refblo= rowmax(m2_501c_r1 m2_501d_r1)
		replace m2refblo =. if refblo!=1
		replace m2refblo = 0 if  (m2_301_r1==0 & refblo==1) // no new visit
		tab1 refblo m2refblo
		
	gen refur = m1_724f if  m2_202_r1==1 // told to get a urine test at m1 and completed m2
	gen m2refur= m2_501e_r1
		replace m2refur =. if refur!=1
		replace m2refur = 0 if  (m2_301_r1==0 & refur==1) // no new visit
		tab1 refur m2refur
	
*-------------------------------------------------------------------------------* 
* 3) Number of facilities visited accross the continuum
gen id=_n
order id, before(respondentid)
		
		g firstfac=facility 
		lab val firstfac a5
		
		foreach v in m2_304a_r1  m2_304b_r1  ///
			m2_304c_r1  m2_304d_r1  m2_304e_r1 ///
			m2_304a_r2  m2_304b_r2  ///
			m2_304c_r2  m2_304d_r2  m2_304e_r2 ///
			m2_304a_r3  m2_304b_r3  ///
			m2_304c_r3  m2_304d_r3  m2_304e_r3 ///
			m2_304a_r4  m2_304b_r4  ///
			m2_304c_r4  m2_304d_r4  m2_304e_r4 ///
			m2_304a_r5  m2_304b_r5  ///
			m2_304c_r5  m2_304d_r5  m2_304e_r5 ///
			m2_304a_r6  m2_304b_r6  ///
			m2_304c_r6  m2_304d_r6  m2_304e_r6 ///
			m2_304a_r7  m2_304b_r7  ///
			m2_304c_r7  m2_304d_r7  m2_304e_r7 ///
			m2_304a_r8  m2_304b_r8  ///
			m2_304c_r8  m2_304d_r8  m2_304e_r8 ///
			m2_304a_r9  m2_304b_r9  ///
			m2_304c_r9  m2_304d_r9  m2_304e_r9 ///
			m2_304a_r10  m2_304b_r10  ///
			m2_304c_r10  m2_304d_r10  m2_304e_r10 {
				recode `v' 96=.
			}
			
	recode m3_503 96=. , g(facdeliv)
	lab val facdeliv Q503
	
	* M4 PNC facilities
	recode m4_404a m4_404b m4_404c (96=.)
	sort id
	
	/*brow id m2_304a_other_r1 m2_304a_other_r2 m2_304a_other_r3 m2_304a_other_r4 m2_304a_other_r5 m2_304a_other_r6 m2_304a_other_r7 m2_304a_other_r8 m2_304b_other_r1 m2_304b_other_r2 m2_304b_other_r3 m2_304b_other_r4 m2_304b_other_r5 m2_304b_other_r6 m2_304b_other_r7 m2_304b_other_r8 m2_304c_other_r1 m2_304c_other_r2 m2_304c_other_r3 m2_304c_other_r4 m2_304c_other_r5 m2_304c_other_r6 m2_304c_other_r7 m2_304c_other_r8 m2_304d_other_r1 m2_304d_other_r2 m2_304d_other_r3 m2_304d_other_r4 m2_304d_other_r5 m2_304d_other_r6 m2_304d_other_r7 m2_304d_other_r8 m2_304e_other_r1 m2_304e_other_r2 m2_304e_other_r3 m2_304e_other_r4 m2_304e_other_r5 m2_304e_other_r6 m2_304e_other_r7 m2_304e_other_r8 m2_304a_other_r9 m2_304b_other_r9 m2_304c_other_r9 m2_304d_other_r9 m2_304e_other_r9 m2_304a_other_r10 m2_304b_other_r10 m2_304c_other_r10 m2_304d_other_r10 m2_304e_other_r10 m3_503_other m4_404a_other m4_404b_other  m4_404c_other  */
	
		foreach v in m2_304a_other_r1 m2_304a_other_r2 m2_304a_other_r3 m2_304a_other_r4 m2_304a_other_r5 m2_304a_other_r6 m2_304a_other_r7 m2_304a_other_r8 m2_304b_other_r1 m2_304b_other_r2 m2_304b_other_r3 m2_304b_other_r4 m2_304b_other_r5 m2_304b_other_r6 m2_304b_other_r7 m2_304b_other_r8 m2_304c_other_r1 m2_304c_other_r2 m2_304c_other_r3 m2_304c_other_r4 m2_304c_other_r5 m2_304c_other_r6 m2_304c_other_r7 m2_304c_other_r8 m2_304d_other_r1 m2_304d_other_r2 m2_304d_other_r3 m2_304d_other_r4 m2_304d_other_r5 m2_304d_other_r6 m2_304d_other_r7 m2_304d_other_r8 m2_304e_other_r1 m2_304e_other_r2 m2_304e_other_r3 m2_304e_other_r4 m2_304e_other_r5 m2_304e_other_r6 m2_304e_other_r7 m2_304e_other_r8 m2_304a_other_r9 m2_304a_other_r10 m2_304b_other_r9 m2_304b_other_r10 m2_304c_other_r9 m2_304c_other_r10 m2_304d_other_r9 m2_304d_other_r10 m2_304e_other_r9 m2_304e_other_r10 m3_503_other m4_404a_other m4_404b_other  m4_404c_other  {
		rename `v' or`v'
		}
	
		save "$user/$analysis/tmpin.dta", replace
	
	* Many facility names were entered as free text
	* Used ChatGPT to assign numerical codes.
	import excel using "$user/$analysis/in_facstrings_coded.xlsx", sheet(Recoded Data) firstrow clear 
		merge 1:1 id using "$user/$analysis/tmpin.dta"
		drop _merge
	
egen n_diff_fac= rownvals(firstfac m2_304a_r1 m2_304a_other_r1 m2_304b_r1 m2_304b_other_r1 ///
			m2_304c_r1 m2_304c_other_r1 m2_304d_r1 m2_304d_other_r1 m2_304e_r1 ///
			m2_304e_other_r1  ///
			m2_304a_r2 m2_304a_other_r2 m2_304b_r2 m2_304b_other_r2 ///
			m2_304c_r2 m2_304c_other_r2 m2_304d_r2 m2_304d_other_r2 m2_304e_r2 ///
			m2_304e_other_r2  ///
			m2_304a_r3 m2_304a_other_r3 m2_304b_r3 m2_304b_other_r3 ///
			m2_304c_r3 m2_304c_other_r3 m2_304d_r3 m2_304d_other_r3 m2_304e_r3 ///
			m2_304e_other_r3  ///
			m2_304a_r4 m2_304a_other_r4 m2_304b_r4 m2_304b_other_r4 ///
			m2_304c_r4 m2_304c_other_r4 m2_304d_r4 m2_304d_other_r4 m2_304e_r4 ///
			m2_304e_other_r4  ///
			m2_304a_r5 m2_304a_other_r5 m2_304b_r5 m2_304b_other_r5 ///
			m2_304c_r5 m2_304c_other_r5 m2_304d_r5 m2_304d_other_r5 m2_304e_r5 ///
			m2_304e_other_r5  ///
			m2_304a_r6 m2_304a_other_r6 m2_304b_r6 m2_304b_other_r6 ///
			m2_304c_r6 m2_304c_other_r6 m2_304d_r6 m2_304d_other_r6 m2_304e_r6 ///
			m2_304e_other_r6  ///
			m2_304a_r7 m2_304a_other_r7 m2_304b_r7 m2_304b_other_r7 ///
			m2_304c_r7 m2_304c_other_r7 m2_304d_r7 m2_304d_other_r7 m2_304e_r7 ///
			m2_304e_other_r7  ///
			m2_304a_r8 m2_304a_other_r8 m2_304b_r8 m2_304b_other_r8 ///
			m2_304c_r8 m2_304c_other_r8 m2_304d_r8 m2_304d_other_r8 m2_304e_r8 ///
			m2_304e_other_r8 m2_304a_r9 m2_304a_other_r9 m2_304b_r9 m2_304b_other_r9 ///
			m2_304c_r9 m2_304c_other_r9 m2_304d_r9 m2_304d_other_r9 m2_304e_r9 ///
			m2_304e_other_r10 m2_304a_r10 m2_304a_other_r10 m2_304b_r10 m2_304b_other_r10 ///
			m2_304c_r10 m2_304c_other_r10 m2_304d_r10 m2_304d_other_r10 m2_304e_r10 ///
			m2_304e_other_r10 facdeliv m3_503_other  m4_404a m4_404b m4_404c ///
			m4_404a_other m4_404b_other  m4_404c_other )
			
			
		*brow id n_diff firstfac	m2_304a_r1  m2_304b_r1  ///
			m2_304c_r1  m2_304d_r1  m2_304e_r1 ///
			m2_304a_r2  m2_304b_r2  ///
			m2_304c_r2  m2_304d_r2  m2_304e_r2 ///
			m2_304a_r3  m2_304b_r3  ///
			m2_304c_r3  m2_304d_r3  m2_304e_r3 ///
			m2_304a_r4  m2_304b_r4  ///
			m2_304c_r4  m2_304d_r4  m2_304e_r4 ///
			m2_304a_r5  m2_304b_r5  ///
			m2_304c_r5  m2_304d_r5  m2_304e_r5 ///
			m2_304a_r6  m2_304b_r6  ///
			m2_304c_r6  m2_304d_r6  m2_304e_r6 ///
			m2_304a_r7  m2_304b_r7  ///
			m2_304c_r7  m2_304d_r7  m2_304e_r7 ///
			m2_304a_r8  m2_304b_r8  ///
			m2_304c_r8  m2_304d_r8  m2_304e_r8 orm2* facdeliv orm3 ///
			m4_404a m4_404b m4_404c  orm4*

		cd "$user/$analysis"
		* Number of facilities visited from first ANC through delivery and 
		* 8 weeks postpartum (among those retained to 8 weeks)
		su n_diff if m4_date!=., det
		graph bar if m4_date!=., over(n_diff) blabel(bar, format(%9.1f)) title(India, size(medium))
		graph save in.gph, replace
		
			graph box n_diff if m4_date!=.
			graph save in2.gph, replace
	
			
	
	
	
	
	
	
	
	
	
	
	
	
	