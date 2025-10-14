
* ETHIOPIA
	global analysis "MNH E-Cohorts-internal/Analyses/Manuscripts/Patient held knowledge/Data for analysis/"
	u "$et_data_final/eco_ET_Complete.dta", clear
	numlabel, add
	* 1) Danger symptoms or history not discussed
	* 2) Non compliance/aherence / incomplete referrals
	* 3) Self directed care (visits not for routine ANC, total nb different facilities)
	
* 1) Discussed your chronic illness and current medicines
		egen chronicmed=rowmax(m1_202a m1_202b m1_202c m1_202d m1_202e m1_204)
		egen dchronicmed=rowmax(m1_718 m1_719 m1_720 m1_721 m1_722 m1_723)
		replace dchronicmed=. if chronicmed==0

* 1) Danger signs experienced so far - discussed or not
	egen m1_anydanger=rowmax(m1_814a-m1_814h)
	egen m1_dangerdisc=rowmax(m1_815_1 m1_815_2 m1_815_3 m1_815_4 m1_815_5 m1_815_6 m1_815_96)
			replace m1_dangerdisc= 0 if (m1_dangerdisc==. | m1_dangerdisc==.a) & m1_anydanger==1
			replace m1_dangerdisc=. if m1_anydanger!=1
			
		forval i=1/8 {
			egen m2_anydanger`i'=rowmax(m2_203a_r`i' m2_203b_r`i' m2_203c_r`i' /// 
					m2_203d_r`i' m2_203e_r`i' m2_203f_r`i' m2_203g_r`i' m2_203h_r`i' )
			recode m2_507_r`i' (1/96=1) , gen(m2_dangerdisc`i')
			replace m2_dangerdisc`i' =0 if m2_301_r1==0 & m2_anydanger`i'==1 
			replace m2_dangerdisc`i'=. if m2_anydanger`i'==0 
					// not discussed if no new ANC visits
				}
				
	egen anydanger=rowmax(m1_anydanger m2_anydanger*)
	egen anydisc=rowmax(m1_dangerdisc m2_dangerdisc*)
	
* 1) Discussed previous obstetric complications
	gen stillb= m1_1002-m1_1003
	recode stillb 1/5=1 -3/-1=0
	egen comp=rowmax(stillb m1_1004 m1_1005 m1_1007 m1_1010)
		// stillb 37, late misc 51 , preterm 12, csect70 , neo death 25
	egen disccomp=rowmax(m1_1011c m1_1011b  m1_1011d m1_1011e m1_1011f)

* 1) Had info on your when you delivered
	 tab m3_501 // delivered in facility N=808
	 
	 recode m3_602a 2=0
	 egen delinfo=rowmax(m3_602a m3_602b) 
	 
* 1) Infant danger signs experienced  - discussed or not
	egen m4_anydanger=rowmax(m4_baby1_diarrhea m4_baby1_fever m4_baby1_lowtemp ///
				m4_baby1_illness m4_baby1_troublebreath m4_baby1_chestprob ///
				m4_baby1_troublefeed m4_baby1_convulsions m4_baby1_jaundice m4_baby1_yellowpalms)
	
	recode m4_baby1_603a 1=0 0=1, gen(m4_dangerdisc)
		replace m4_dangerdisc=. if m4_anydanger!=1 
		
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
		recode `v' 1/2=0 3=1 4/6=0 7=1 8/11=0, g(hosp`v')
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
gen id=redcap_record_id
order id, before(redcap_record_id)

		recode facility 96=23
		lab def FacilityLabel 23 "St. Fransisco catholic health center (23)" , add
		lab val facility FacilityLabel
		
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
			m2_304c_r8  m2_304d_r8  m2_304e_r8 {
				recode `v' 23=.
			}
	recode m3_503 96/97=. , g(facdeliv)
	lab val facdeliv m3_503
	
	* M4 PNC facilities
	foreach v in m4_404a m4_404b m4_404c  {
		recode `v'  96/99=. 23=.
		}
	sort id
	
	brow id m2_304a_other_r1 m2_304a_other_r2 m2_304a_other_r3 m2_304a_other_r4 ///
	m2_304a_other_r5 m2_304a_other_r6 m2_304a_other_r7 m2_304a_other_r8 ///
	m2_304b_other_r1 m2_304b_other_r2 m2_304b_other_r3 m2_304b_other_r4 ///
	m2_304b_other_r5 m2_304b_other_r6 m2_304b_other_r7 m2_304b_other_r8 ///
	m2_304c_other_r1 m2_304c_other_r2 m2_304c_other_r3 m2_304c_other_r4 ///
	m2_304c_other_r5 m2_304c_other_r6 m2_304c_other_r7 m2_304c_other_r8 ///
	m2_304d_other_r1 m2_304d_other_r2 m2_304d_other_r3 m2_304d_other_r4 ///
	m2_304d_other_r5 m2_304d_other_r6 m2_304d_other_r7 m2_304d_other_r8 ///
	m2_304e_other_r1 m2_304e_other_r2 m2_304e_other_r3 m2_304e_other_r4 ///
	m2_304e_other_r5 m2_304e_other_r6 m2_304e_other_r7 m2_304e_other_r8 ///
	m3_503_inside_zone_other m3_503_outside_zone_other ///
	m4_404a_other_1 m4_404a_other_2 m4_404b_other_1 m4_404b_other_2 ///
	m4_404c_other_1 m4_404c_other_2
	
		foreach v in m2_304a_other_r1 m2_304a_other_r2 m2_304a_other_r3 m2_304a_other_r4 ///
	m2_304a_other_r5 m2_304a_other_r6 m2_304a_other_r7 m2_304a_other_r8 ///
	m2_304b_other_r1 m2_304b_other_r2 m2_304b_other_r3 m2_304b_other_r4 ///
	m2_304b_other_r5 m2_304b_other_r6 m2_304b_other_r7 m2_304b_other_r8 ///
	m2_304c_other_r1 m2_304c_other_r2 m2_304c_other_r3 m2_304c_other_r4 ///
	m2_304c_other_r5 m2_304c_other_r6 m2_304c_other_r7 m2_304c_other_r8 ///
	m2_304d_other_r1 m2_304d_other_r2 m2_304d_other_r3 m2_304d_other_r4 ///
	m2_304d_other_r5 m2_304d_other_r6 m2_304d_other_r7 m2_304d_other_r8 ///
	m2_304e_other_r1 m2_304e_other_r2 m2_304e_other_r3 m2_304e_other_r4 ///
	m2_304e_other_r5 m2_304e_other_r6 m2_304e_other_r7 m2_304e_other_r8 ///
	m3_503_inside_zone_other m3_503_outside_zone_other ///
	m4_404a_other_1 m4_404a_other_2 m4_404b_other_1 m4_404b_other_2 ///
	m4_404c_other_1 m4_404c_other_2 {
		rename `v' or`v'
	}
	save "$user/$analysis/tmpet.dta", replace
	
	* Many facility names were entered as free text
	* Used ChatGPT to assign numerical codes.
	import excel using "$user/$analysis/et_facstrings_coded.xlsx", sheet(Recoded Data) firstrow clear 
		merge 1:1 id using "$user/$analysis/tmpet.dta"
		drop _merge
	
egen n_diff_fac= rownvals(facility m2_304a_r1 m2_304a_other_r1 m2_304b_r1 m2_304b_other_r1 ///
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
			m2_304e_other_r8 facdeliv m3_503_inside_zone_other m3_503_outside_zone_other ///
			m4_404a m4_404b m4_404c ///
			m4_404a_other_1 m4_404a_other_2 m4_404b_other_1 m4_404b_other_2 ///
			m4_404c_other_1 m4_404c_other_2  )
			
			
		*brow id n_diff facility	m2_304a_r1  m2_304b_r1  ///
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
			m2_304c_r8  m2_304d_r8  m2_304e_r8 orm2* facdeliv orm3* ///
			m4_404a m4_404b m4_404c  orm4*

		cd "$user/$analysis"
		* Number of facilities visited from first ANC through delivery and 
		* 8 weeks postpartum (among those retained to 8 weeks)
		su n_diff if m4_date!=., det
		graph bar if m4_date!=., over(n_diff) blabel(bar, format(%9.1f)) title(Ethiopia, size(medium))
		graph save et.gph, replace
		
			graph box n_diff if m4_date!=.
				graph save et2.gph, replace
	
	
	
	
	
	
	
	
	
		
		
		
		
		

