	
* KENYA
	global analysis "MNH E-Cohorts-internal/Analyses/Manuscripts/Patient held knowledge/Data for analysis/"
	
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

* 1) Had info on your when you delivered
	 tab m3_501 // delivered in facility N=808
	 
	 recode m3_602a 3=0
	 egen delinfo=rowmax(m3_602a m3_602b) 
	  
* 1) Infant danger signs experienced  - discussed or not
	egen m4_anydanger=rowmax(m4_baby1_diarrhea m4_baby1_fever m4_baby1_lowtemp ///
				m4_baby1_illness m4_baby1_troublebreath m4_baby1_chestprob ///
				m4_baby1_troublefeed m4_baby1_convulsions m4_baby1_jaundice )
	
	recode m4_baby1_603a 1=0 0=1, g(m4_dangerdisc)
	
*2) Adherence 
	tab anc1ifa
	egen takingifa=rowmax(m2_601a_r1  m2_603_r1 ) // asked differently in Kenya
	
	gen refult = m1_724i if  m2_202_r1==1 // told to get ultrasound at m1 and completed m2_r1
	gen m2refult= m2_501f_r1 
		replace m2refult =. if refult!=1
		replace m2refult = 0 if  (m2_301_r1==0 & refult==1) // no new visit
		tab refult
		tab m2refult

	
	egen refhosp = rowmax(m1_724c m1_724e) if  m2_202_r1==1 // told to go to hosp for ANC at m1 and completed m2
	
	foreach v in m2_303a_r1 m2_303b_r1 m2_303c_r1 m2_303d_r1 m2_303e_r1 {
		recode `v' 1/2=0 3=1 4/7=0 8=1 9/10=0, g(hosp`v')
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

		recode facility_name2 10=18 11=16 12=19 13=11 14=10 15=20 16=23 ///
				17=21 18=12 19=13 20=24 21=14, g(firstfac)
		lab val firstfac q_304_1 // 23 is Kauwi Sub County Hospital
		// 24 is Katse Health Centre // 25 is St teresas nursing home 
		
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
			m2_304c_r8  m2_304d_r8  m2_304e_r8{
				recode `v' -96=.
			}
	recode m3_503 -98/-96=. , g(facdeliv)
	lab val facdeliv q_304_1
	
	* M4 PNC facilities
	foreach v in m4_404a m4_404b m4_404c m4_404d m4_404e m4_404f {
		recode `v' 24=1 25=2 26=3 27=4 28=5 29=6 31=8 32=9 37=10 36=11 ///
			41=12 42=13 44=14 34=16 33=18 35=19 38=20 40=21 39=23 ///
			43=24 45=25 96=.
			lab val `v' q_304_1
		}
	sort id
	
	brow id m2_304a_other_r1 m2_304a_other_r2 m2_304a_other_r3 m2_304a_other_r4 m2_304a_other_r5 m2_304a_other_r6 m2_304a_other_r7 m2_304a_other_r8 m2_304b_other_r1 m2_304b_other_r2 m2_304b_other_r3 m2_304b_other_r4 m2_304b_other_r5 m2_304b_other_r6 m2_304b_other_r7 m2_304b_other_r8 m2_304c_other_r1 m2_304c_other_r2 m2_304c_other_r3 m2_304c_other_r4 m2_304c_other_r5 m2_304c_other_r6 m2_304c_other_r7 m2_304c_other_r8 m2_304d_other_r1 m2_304d_other_r2 m2_304d_other_r3 m2_304d_other_r4 m2_304d_other_r5 m2_304d_other_r6 m2_304d_other_r7 m2_304d_other_r8 m2_304e_other_r1 m2_304e_other_r2 m2_304e_other_r3 m2_304e_other_r4 m2_304e_other_r5 m2_304e_other_r6 m2_304e_other_r7 m2_304e_other_r8 m3_503_final m4_404a_other m4_404b_other  m4_404c_other  m4_404d_other  m4_404e_other  m4_404f_other
	
		foreach v in m2_304a_other_r1 m2_304a_other_r2 m2_304a_other_r3 m2_304a_other_r4 m2_304a_other_r5 m2_304a_other_r6 m2_304a_other_r7 m2_304a_other_r8 m2_304b_other_r1 m2_304b_other_r2 m2_304b_other_r3 m2_304b_other_r4 m2_304b_other_r5 m2_304b_other_r6 m2_304b_other_r7 m2_304b_other_r8 m2_304c_other_r1 m2_304c_other_r2 m2_304c_other_r3 m2_304c_other_r4 m2_304c_other_r5 m2_304c_other_r6 m2_304c_other_r7 m2_304c_other_r8 m2_304d_other_r1 m2_304d_other_r2 m2_304d_other_r3 m2_304d_other_r4 m2_304d_other_r5 m2_304d_other_r6 m2_304d_other_r7 m2_304d_other_r8 m2_304e_other_r1 m2_304e_other_r2 m2_304e_other_r3 m2_304e_other_r4 m2_304e_other_r5 m2_304e_other_r6 m2_304e_other_r7 m2_304e_other_r8 m3_503_final m4_404a_other m4_404b_other  m4_404c_other  m4_404d_other  m4_404e_other  m4_404f_other {
		rename `v' or`v'
	}
	save "$user/$analysis/tmpke.dta", replace
	
	* Many facility names were entered as free text
	* Used ChatGPT to assign numerical codes.
	import excel using "$user/$analysis/ke_facstrings_coded.xlsx", sheet(Recoded Data) firstrow clear 
		merge 1:1 id using "$user/$analysis/tmpke.dta"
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
			m2_304e_other_r8 facdeliv m3_503_final  m4_404a m4_404b m4_404c ///
			m4_404d m4_404e m4_404f m4_404a_other m4_404b_other  m4_404c_other  m4_404d_other ///
			m4_404e_other  m4_404f_other  )
			
			
		brow id n_diff firstfac	m2_304a_r1  m2_304b_r1  ///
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
			m4_404a m4_404b m4_404c ///
			m4_404d m4_404e m4_404f orm4*

		cd "$user/$analysis"
		* Number of facilities visited from first ANC through delivery and 
		* 8 weeks postpartum (among those retained to 8 weeks)
		su n_diff if m4_date!=., det
		graph bar if m4_date!=., over(n_diff) blabel(bar, format(%9.1f)) title(Kenya, size(medium))
			graph save ke.gph, replace
		
		graph box n_diff if m4_date!=.
			graph save ke2.gph, replace
	
	
	
	
	
	
	
	