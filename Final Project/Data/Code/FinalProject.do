*Gael Atta
*ECON 2708 FINAL PROJECT
clear
set more off
capture log close
set type double

*set working directory
cd "/Users/gaelatta/Desktop/ECON_2708/Final Project/Data"

log using "Logs/FinalProject.log", replace 

**************
* Input data *
**************

*import data
*import excel "Input/FinalProject_new.xlsx", firstrow clear
* save "Input/Economic Growth Indicators.dta", replace
use "Input/Economic Growth Indicators.dta", replace


**************************
* Clean and Prepare Data *
**************************

	describe
	summarize

	list YR1960 if !missing(YR1960) in 1/10
	foreach var of varlist YR* {
		replace `var' = subinstr(`var', "..", "", .) // Remove commas
		replace `var' = trim(`var')                 // Trim spaces
	}

	destring YR*, replace

	drop SeriesCode 

	duplicates report CountryName CountryCode SeriesName

	reshape long YR, i(SeriesName CountryName) j(Year)

	* Create new variable names based on SeriesName
	gen varname = strtoname(substr(SeriesName, 1, 30)) //coverts to valid var names with underscores
	replace varname = lower(varname) //convert to lowercase 

	drop SeriesName

	* Reshape back to wide, making Seriesname the new variable names
	reshape wide YR, i(CountryName CountryCode Year) j(varname) string
	
	drop if Year < 2000

	summarize
	describe

	*Remove the first two charcters from the variable names ("YR")
	foreach var of varlist YR* {
		rename `var' `=substr("`var'", 3, .)'
	}

	*renaming  variables 
	rename CountryName country
	rename Year year
	rename CountryCode countrycode
	rename deposit_interest_rate____ deposit_interest_rate
	rename foreign_direct_investment__net foreign_direct_investment_net
	rename gdp_growth__annual___ gdp_growth
	rename gdp_per_capita_growth__annual_ gdp_per_capita_growth
	rename general_government_final_consu government_consumption
	rename  gross_fixed_capital_formation_  gross_fixed_capital
	rename inflation__consumer_prices__an inflation_consumer_prices
	rename inflation__gdp_deflator__annua inflation_gdp_deflator
	rename lending_interest_rate____ lending_interest_rate
	rename real_interest_rate____ real_interest_rate 
	rename trade____of_gdp_ trade_of_gdp
	rename unemployment__total____of_tota unemployment_total 
	


*******************
* Data Exploration*
*******************
	*summarize key variables
	summarize gdp_growth, detail
	summarize gdp_per_capita, detail
	summarize inflation_consumer_prices, detail
	summarize real_interest_rate, detail

	*adding 1 to gdp growth and gdp per capita growth
	gen gdp_growth_adj = 1 + gdp_growth
	gen gdp_per_capita_growth_adj=1+gdp_per_capita_growth

	*taking the log of gdp growth and gdp per capita growth
	gen log_gdp_growth = log(gdp_growth_adj)
	gen log_gdp_per_capita = log(gdp_per_capita_growth_adj)

	*getting a summary of the log variables
	summarize log_gdp_growth, detail
	summarize log_gdp_per_capita, detail

	replace log_gdp_growth = . if log_gdp_growth > 10

	*adding 1 and taking the log of inflation and interest rates
	gen inflation_adj = 1 + inflation_consumer_prices
	generate log_inflation = log(inflation_adj)
	
	gen real_interest_adj = 1 + real_interest_rate
	gen real_interest_log = log(real_interest_adj)
	
	
	
	*encode country so it can become a dummy var
	encode country, gen (country_encoded)


		*generating graphs comparing gdp growth and gdp per capita growth to inflation and interest rates
		
		**gdp growth vs inflation**
	twoway (scatter log_gdp_growth log_inflation if inlist(country, "Norway", "Germany", "Switzerland", "Denmark", "Iceland", "Hong Kong", "Canada", "United States", "Japan")) (lfit log_gdp_growth log_inflation if inlist(country, "Norway", "Germany", "Switzerland", "Denmark", "Iceland", "Hong Kong", "Canada", "United States", "Japan")), title("Nominal Inflation Rates vs Real GDP Growth (Devoloped Countries)") ///
	xtitle("Log of Nominal Inflation") ///
	ytitle("Log of Real GDP Growth")
	graph export "Output/Inflation vs GDP growth(Developed).jpg", replace
	


	twoway (scatter log_gdp_growth log_inflation if inlist(country, "India", "Nigeria", "Bangladesh", "Pakistan", "Brazil", "Mexico", "Egypt", "Vietnam", "Libya")) (lfit log_gdp_growth log_inflation  if inlist(country, "India", "Nigeria", "Bangladesh", "Pakistan", "Brazil", "Mexico", "Egypt", "Vietnam", "Libya")), title("Nominal Inflation Rates vs Real GDP Growth (Developing Countries)") ///
	xtitle("Log of Nominal Inflation") ///
	ytitle("Log of Real GDP Growth")
	graph export "Output/Inflation vs GDP growth (Developing Countries).jpg", replace
	
	
	**gdp growth vs real interest rate***
		twoway (scatter log_gdp_growth real_interest_log if inlist(country, "Norway", "Germany", "Switzerland", "Denmark", "Iceland", "Hong Kong", "Canada", "United States", "Japan")) (lfit log_gdp_growth real_interest_log if inlist(country, "Norway", "Germany", "Switzerland", "Denmark", "Iceland", "Hong Kong", "Canada", "United States", "Japan")), title("Real Interest Rates vs Real GDP Growth (Developed Countries)") ///
	xtitle("Log of Real Interest Rate") ///
	ytitle("Log of Real GDP Growth")
	graph export "Output/Interest Rates vs GDP Growth(Developed).jpg", replace
	

	twoway (scatter log_gdp_growth real_interest_log if inlist(country, "India", "Nigeria", "Bangladesh", "Pakistan", "Brazil", "Mexico", "Egypt", "Vietnam", "Libya")) (lfit log_gdp_growth real_interest_log  if inlist(country, "India", "Nigeria", "Bangladesh", "Pakistan", "Brazil", "Mexico", "Egypt", "Vietnam", "Libya")), title("Real Interest  Rates vs Real GDP Growth (Developing Countries)") ///
	xtitle("Log of Real Interest Rate") ///
	ytitle("Log of Real GDP Growth")
	graph export "Output/Interest Rates vs GDP Growth(Developing).jpg", replace
	
	
	//create real interest lag variables 
	tsset country_encoded year 
	//1 year behind
	gen real_interest_lag = L.real_interest_log
	//2 years behind
	gen real_interest_lag2 = L2.real_interest_log
	
	
	***1 year lag in interest rates vs gdp growth ***
		twoway (scatter log_gdp_growth real_interest_lag if inlist(country, "Norway", "Germany", "Switzerland", "Denmark", "Iceland", "Hong Kong", "Canada", "United States", "Japan")) (lfit log_gdp_growth real_interest_lag if inlist(country, "Norway", "Germany", "Switzerland", "Denmark", "Iceland", "Hong Kong", "Canada", "United States", "Japan")), title("Real Interest Rates (1 Year Lag) vs Real GDP Growth (Developed Countries)") ///
	xtitle("Log of Real Interest Rate") ///
	ytitle("Log of Real GDP Growth")
	graph export "Output/Interest Rates vs GDP Growth(Developed)-1yearlag.jpg", replace
	

	twoway (scatter log_gdp_growth real_interest_lag if inlist(country, "India", "Nigeria", "Bangladesh", "Pakistan", "Brazil", "Mexico", "Egypt", "Vietnam", "Libya")) (lfit log_gdp_growth real_interest_lag  if inlist(country, "India", "Nigeria", "Bangladesh", "Pakistan", "Brazil", "Mexico", "Egypt", "Vietnam", "Libya")), title("Real Interest  Rates (1 Year Lag) vs Real GDP Growth (Developing Countries)") ///
	xtitle("Log of Real Interest Rate") ///
	ytitle("Log of Real GDP Growth")
	graph export "Output/Interest Rates vs GDP Growth(Developing)-1yearlag.jpg", replace
	
	
	***2 year lag in interest rates vs gdp growth ***
	twoway (scatter log_gdp_growth real_interest_lag2 if inlist(country, "Norway", "Germany", "Switzerland", "Denmark", "Iceland", "Hong Kong", "Canada", "United States", "Japan")) (lfit log_gdp_growth real_interest_lag2 if inlist(country, "Norway", "Germany", "Switzerland", "Denmark", "Iceland", "Hong Kong", "Canada", "United States", "Japan")), title("Real Interest Rates (2 Year Lag) vs Real GDP Growth (Developed Countries)") ///
	xtitle("Log of Real Interest Rate") ///
	ytitle("Log of Real GDP Growth")
	graph export "Output/Interest Rates vs GDP Growth(Developed)-2yearlag.jpg", replace
	

	twoway (scatter log_gdp_growth real_interest_lag2 if inlist(country, "India", "Nigeria", "Bangladesh", "Pakistan", "Brazil", "Mexico", "Egypt", "Vietnam", "Libya")) (lfit log_gdp_growth real_interest_lag2  if inlist(country, "India", "Nigeria", "Bangladesh", "Pakistan", "Brazil", "Mexico", "Egypt", "Vietnam", "Libya")), title("Real Interest  Rates (2 Year Lag) vs Real GDP Growth (Developing Countries)") ///
	xtitle("Log of Real Interest Rate") ///
	ytitle("Log of Real GDP Growth")
	graph export "Output/Interest Rates vs GDP Growth(Developing)-2yearlag.jpg", replace
	

	*checking for collinearity between the three key variables
	correlate log_gdp_growth log_inflation real_interest_log
	
	


**********************
* Regression Analysis*
**********************

	*correlation between the thre real interest rates
	*deposit and lending have a close relation ship therefore only one is needed for the regression 
	corr deposit_ lending_ real_interest_rate
	drop lending_
	
	
	*correlation between both the inflations
	*inflation_consumer prices are needed only
	corr inflation_consumer_prices inflation_gdp_deflator
	
	*correlation between both gdp variables there is a clsoe relationship therefore gdp growth is used
	corr log_gdp_growth log_gdp_per_capita

	
	***Regression using gdp growth as a dependent variables****
	reg log_gdp_growth log_inflation real_interest_log deposit_interest_rate foreign_direct_investment_net government_consumption gross_fixed_capital trade_of_gdp unemployment_total
	outreg2 using "Output/Reg1.xml", replace
		
	reg log_gdp_growth log_inflation real_interest_log deposit_interest_rate foreign_direct_investment_net government_consumption gross_fixed_capital trade_of_gdp unemployment_total i.year
	outreg2 using "Output/Reg2.xml", replace

	reg log_gdp_growth log_inflation real_interest_log deposit_interest_rate foreign_direct_investment_net government_consumption gross_fixed_capital trade_of_gdp unemployment_total i.year i.country_encoded
	outreg2 using "Output/Reg3.xml", replace
	
		reg log_gdp_growth log_inflation real_interest_log deposit_interest_rate foreign_direct_investment_net government_consumption gross_fixed_capital trade_of_gdp i.year i.country_encoded
		outreg2 using "Output/Reg4.xml", replace
	
	reg log_gdp_growth log_inflation real_interest_log deposit_interest_rate foreign_direct_investment_net government_consumption gross_fixed_capital i.year i.country_encoded
	outreg2 using "Output/Reg5.xml", replace
	
	reg log_gdp_growth log_inflation real_interest_log deposit_interest_rate foreign_direct_investment_net government_consumption i.year i.country_encoded
	outreg2 using "Output/Reg6.xml", replace
	
	reg log_gdp_growth log_inflation real_interest_log deposit_interest_rate foreign_direct_investment_net i.year i.country_encoded
	outreg2 using "Output/Reg7.xml", replace
	
	reg log_gdp_growth log_inflation real_interest_log deposit_interest_rate foreign_direct_investment_net i.year i.country_encoded
	outreg2 using "Output/Reg8.xml", replace
	
	reg log_gdp_growth log_inflation real_interest_log deposit_interest_rate  i.year i.country_encoded
	outreg2 using "Output/Reg9.xml", replace
	
	reg log_gdp_growth log_inflation real_interest_log i.year i.country_encoded
	outreg2 using "Output/Reg10.xml", replace
			
			
log close 

*EOF
	
	
	
	
	
	
	
	
