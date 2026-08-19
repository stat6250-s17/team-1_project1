* Adapted from STAT6250-02_s17-team-1_project1_data_preparation.sas (team-1_project1).
  Original script pulled the CMS "Hospital General Information" dataset from a hosted
  HospInfo-Updated.xls over PROC HTTP + PROC IMPORT. That download is replaced below with
  a small inline sample carrying the same columns/values documented in the original
  script's header comment (Hospital General Information, keyed by Provider_ID), so the
  rest of the pipeline -- the KEEP/RETAIN analytic-file build and the two PROC MEANS +
  PROC SORT blocks -- runs unmodified against representative rows;
;

data HospInfo_raw;
    infile datalines dsd dlm='|';
    length Provider_ID $6 Hospital_Name $40 State $2 Hospital_Type $24
           Hospital_Ownership $40 Mortality_comparison $30 Safety_comparison $30
           Readmission_comparison $30 Patient_experience_comparison $30
           Effectiveness_comparison $30 Timeliness_comparison $30
           Efficient_use_of_medical_imaging $30;
    input Provider_ID $ Hospital_Name $ State $ Hospital_Type $
          Hospital_Ownership $ Hospital_overall_rating
          Mortality_comparison $ Safety_comparison $
          Readmission_comparison $ Patient_experience_comparison $
          Effectiveness_comparison $ Timeliness_comparison $
          Efficient_use_of_medical_imaging $;
    datalines;
010001|SOUTHEAST REGIONAL MEDICAL CTR|AL|Acute Care Hospitals|Government - Hospital District or Authority|3|Same as the National average|Below the National average|Same as the National average|Below the National average|Same as the National average|Same as the National average|Same as the National average
010002|MARSHALL COUNTY HOSPITAL|AL|Acute Care Hospitals|Voluntary non-profit - Private|4|Above the National average|Same as the National average|Above the National average|Same as the National average|Above the National average|Same as the National average|Same as the National average
010003|CRENSHAW COMMUNITY HOSPITAL|AL|Critical Access Hospitals|Proprietary|2|Below the National average|Below the National average|Same as the National average|Below the National average|Below the National average|Same as the National average|Not Available
010004|ST VINCENTS EAST|AL|Acute Care Hospitals|Voluntary non-profit - Church|5|Above the National average|Above the National average|Above the National average|Above the National average|Above the National average|Above the National average|Same as the National average
010005|DEKALB REGIONAL MEDICAL CTR|AL|Acute Care Hospitals|Government - State|3|Same as the National average|Same as the National average|Same as the National average|Same as the National average|Same as the National average|Same as the National average|Same as the National average
340001|HACKENSACK UNIVERSITY MED CTR|NJ|Acute Care Hospitals|Voluntary non-profit - Other|4|Above the National average|Same as the National average|Above the National average|Above the National average|Above the National average|Same as the National average|Above the National average
340002|JERSEY SHORE MEDICAL CENTER|NJ|Acute Care Hospitals|Government - Local|2|Below the National average|Below the National average|Below the National average|Below the National average|Below the National average|Below the National average|Same as the National average
330001|NYU LANGONE MEDICAL CENTER|NY|Acute Care Hospitals|Voluntary non-profit - Private|5|Above the National average|Above the National average|Above the National average|Above the National average|Above the National average|Above the National average|Above the National average
330002|ROCHESTER GENERAL HOSPITAL|NY|Critical Access Hospitals|Government - Federal|3|Same as the National average|Not Available|Same as the National average|Same as the National average|Same as the National average|Not Available|Not Available
330003|BUFFALO COMMUNITY HOSPITAL|NY|Acute Care Hospitals|Proprietary|1|Below the National average|Below the National average|Below the National average|Below the National average|Below the National average|Below the National average|Below the National average
300001|ATLANTA REGIONAL MEDICAL CTR|GA|Acute Care Hospitals|Voluntary non-profit - Church|4|Above the National average|Above the National average|Same as the National average|Above the National average|Above the National average|Above the National average|Same as the National average
300002|SAVANNAH MEMORIAL HOSPITAL|GA|Acute Care Hospitals|Government - Hospital District or Authority|3|Same as the National average|Same as the National average|Same as the National average|Below the National average|Same as the National average|Same as the National average|Same as the National average
;
run;

* check raw Hospital dataset for duplicates with respect to its composite key;
proc sort
	nodupkey
	data=HospInfo_raw
	dupout=HospInfo_raw_dups
	out=_null_
    ;
    by
    	Provider_ID
    ;
run;

data HospInfo_analytic_file;
    retain
    	Provider_ID
		Hospital_Name
		State
		Hospital_Type
		Hospital_Ownership
		Hospital_overall_rating
		Mortality_comparison
		Safety_comparison
		Readmission_comparison
		Patient_experience_comparison
		Effectiveness_comparison
		Timeliness_comparison
		Efficient_use_of_medical_imaging
    ;
    keep
        Provider_ID
		Hospital_Name
		State
		Hospital_Type
		Hospital_Ownership
		Hospital_overall_rating
		Mortality_comparison
		Safety_comparison
		Readmission_comparison
		Patient_experience_comparison
		Effectiveness_comparison
		Timeliness_comparison
		Efficient_use_of_medical_imaging
    ;
    set HospInfo_raw;
run;

proc means
	noprint
	data=HospInfo_analytic_file
	mean
    ;
    class
    	Hospital_Ownership
    ;
    var
    	Hospital_overall_rating
    ;
    output
    	out=HospInfo_analytic_file_temp
    ;
run;

proc sort
	data=HospInfo_analytic_file_temp(where=(_STAT_="MEAN"))
    ;
    by
    	descending Hospital_overall_rating
    ;
run;

proc print data=HospInfo_analytic_file_temp(where=(_STAT_="MEAN"));
    id Hospital_Ownership;
    var Hospital_overall_rating _FREQ_;
run;

Data HospInfo_analytic_file2;
set HospInfo_analytic_file;
proc means
    noprint
	data=HospInfo_analytic_file
	mean
    ;
    class
    	State
    ;
    var
    	Hospital_overall_rating
    ;
    output
    	out=HospInfo_analytic_file_temp2
    ;

run;

proc sort
	data=HospInfo_analytic_file_temp2(where=(_STAT_="MEAN"))
    ;
    by
    	descending Hospital_overall_rating
    ;
run;

proc print data=HospInfo_analytic_file_temp2(where=(_STAT_="MEAN"));
    id State;
    var Hospital_overall_rating _FREQ_;
run;
