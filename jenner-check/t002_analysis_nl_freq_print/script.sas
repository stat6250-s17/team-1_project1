* Adapted from STAT6250-02_s17-team-1_project1_data_analysis_by_NL.sas (team-1_project1).
  Original script %included the team's data-preparation file (which downloads the CMS
  Hospital General Information dataset over HTTP) to build HospInfo_analytic_file,
  HospInfo_analytic_file_temp (mean rating by Hospital_Ownership) and
  HospInfo_analytic_file_temp2 (mean rating by State), then ran the PROC PRINT / PROC FREQ
  research questions below. The %include + HTTP download is replaced with the same small
  inline sample used across this repo's bundles so the three research-question PROC steps
  run unmodified against representative rows;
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

data HospInfo_analytic_file;
    set HospInfo_raw;
run;

proc means noprint data=HospInfo_analytic_file mean;
    class Hospital_Ownership;
    var Hospital_overall_rating;
    output out=HospInfo_analytic_file_temp;
run;

proc means noprint data=HospInfo_analytic_file mean;
    class State;
    var Hospital_overall_rating;
    output out=HospInfo_analytic_file_temp2;
run;

title1
'Research Question: Which Hospital Ownership Type has the highest average of overall rating?'
;

title2
'Rationale: This could let us determine which type of hospital is better.'
;

*
Methodology: Use PROC PRINT to print just the first ten observations from
the temporary dataset created in the corresponding data-prep file.
;

proc print
    noobs
        data=HospInfo_analytic_file_temp(where=(_STAT_="MEAN"))
    ;
    id
	Hospital_Ownership
    ;
    var
        Hospital_overall_rating
    ;
run;
title;
footnote;


title1
'Research Question: How many hospitals have a below the national average rating for mortality?'
;

title2
'Rationale: This would allow us to how well hospitals are doing with keeping patients alive.'
;

*
Methodology: By using proc freq, we can see the number of hospitals that have a
below the national average rating and the percentage.
;

proc freq
    data=HospInfo_analytic_file
    ;
    tables
        Mortality_comparison
    ;
run;
title;
footnote;


title1
'Research Question: Which State has the highest average overall rating of hospitals?'
;

title2
'Rationale: If we compare this to state population size, we might be able to find out if population has
an effect on the effectiveness of a hospital.'
;

*
Methodology: Use PROC PRINT to print just the first ten observations from
the temporary dataset created in the corresponding data-prep file.
;

proc print
    noobs
        data=HospInfo_analytic_file_temp2(where=(_STAT_="MEAN"))
    ;
    id
        State
    ;
    var
        Hospital_overall_rating
    ;
run;
title;
footnote;
