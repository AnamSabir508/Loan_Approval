create database bank_loan;
use bank_loan;
select * from loan_approved_clean;
alter table loan_approved_clean rename to l_approved;

 -- 1 View the first 10 records from the table.
select * from l_approved limit 10;

-- 2 Count the total number of loan applications.
select count(*) as total_application from l_approved;

select * from l_approved;

-- 2 alter table l_approved drop column MyUnkownColumn;
select * from l_approved;


-- 3 List all unique property areas.
select distinct(property_area) from l_approved;


-- 4 Show all applicants who are self-employed and have an income above 5000.
select * from l_approved where Self_Employed='yes'and ApplicantIncome+CoapplicantIncome>'5000';

select distinct(self_employed) from l_approved;

--  5  total applications and approval rate by gender. 
select count(*) Gender ,sum(
	case when Loan_Status='Y' then 1 else 0 end )*100/count(*) as approval_rate 
    from l_approved group by Gender; 


 -- 6  Show approval rate by property area. 

select Property_Area ,
	round(sum(case when Loan_status = 'Y' then 1 else 0 end),2) as Total,
	round(sum(case when Loan_status = 'Y' then 1 else 0 end),2)*100/count(*) as approval_rate 
    from l_approved group by Property_Area ;
 
-- 7  Find the total number of approved loans.
select count(*) from l_approved where Loan_status = 'y';

-- 8  Find average loan amount by education level. 
select education, round(avg(loanamount),2) from l_approved group by Education;

-- 9  Find average total income (Applicant + Coapplicant) by marital status. 

select Married,round(avg(Applicantincome + Coapplicantincome),2) as avg_total_income from l_approved group by Married ;



-- 10 Show average loan amount by credit history.cre
select credit_history , round(avg(loanamount),2) as avg_total_income from l_approved group by Credit_History;


--  11 Show applicants who are graduates, not self-employed, and have loan amount greater than 150.
 
select * from l_approved where Education='Graduate'  and self_employed='No' and loanamount>150 ;


select *from l_approved ;

-- 12 Display approved loans from urban area with good credit history. 
select *from l_approved where Loan_Status='Y' and Property_Area='Urban' and Credit_History='1';

-- 13 List top 5 applicants with highest total income.

select* , (ApplicantIncome+CoapplicantIncome) as Total_income from l_approved order by  Total_income desc limit 5;

 
--  14 Create derived columns for total income.
 
select *, (applicantincome+coapplicantincome) as Total_income from l_approved;


--  15 Classify applicants into income groups (Low, Medium, High) based on applicant income. 

select Loan_ID ,
	ApplicantIncome,
    case 
    when applicantincome <3000 then 'low_income'
        when applicantincome between 3000 and 6000 then 'Medium_income'
        else 'High_income'
	end as income_group 
    from l_approved;


select ApplicantIncome from l_approved  order by ApplicantIncome desc ;


--  16 Find average loan amount for each income group.

select 
	case when ApplicantIncome<3000 then 'low_income'
    when Applicantincome between 3000 and 6000 then 'medium_income'
    else 'High_income'
    end as income_group
 , round(avg(loanamount),2)  as avg_loan_amnt from l_approved group by income_group ; 


 -- Subqueries & Nested Analysis 
 
-- 17 Find applicants whose loan amount is greater than the overall average loan amount. 
select Loan_ID from l_approved  where loanamount = (select max(loanamount) from l_approved);
select loan_Id from l_approved where LoanAmount >=(select avg(LoanAmount) from l_approved) ;


-- 18. Identify the property area with the highest average total income. 

select property_area, round(avg(ApplicantIncome+coapplicantincome),2) as avg_income from l_approved group by Property_Area order by avg_income desc limit 1 ;
 

-- 19 List all applicants whose income is above the average income of their education category. 
select * from l_approved t1
where (ApplicantIncome+CoapplicantIncome)>(select avg(ApplicantIncome+CoapplicantIncome) from l_approved t2
where t1.Education=t2.Education);


 -- Window Functions 
 
 
-- 20 Rank applicants based on total income (highest income rank = 1). 

select Loan_ID , Applicantincome+Coapplicantincome as Tota_income ,
rank() over(order by (Applicantincome+Coapplicantincome) desc ) as rank_no from l_approved;

-- 21 Show average loan amount per property area using a window function. 

select Loan_ID , LoanAmount , Property_Area ,round(avg(Loanamount)
over (partition by Property_Area),2) as avg_loan_per_area from l_approved;

-- 22 Calculate approval rate by education using grouping or window function.

select Education ,(
	round(sum( case when Loan_Status='Y' then 1 else 0 end ),2))*100/count(*) as approval_rate 
    from l_approved group by Education ;
    

 -- Business Insights & Combined Analysis 


-- 23. Compare approval rate by credit history and education level to find which combination performs best. 

select Credit_History , Education, count(*) as total_applicants ,
   sum( (case when loan_status = 'y' then  1 else 0 end )) as Approved,
        round(sum(case when loan_status = 'y' then  1 else 0 end )*100/count(*) ,2 )
        as approval_rate from l_approved group by Credit_History,Education order by approval_rate desc;



-- 24. Find the combination of property area and education with the highest approval rate. 

select Property_Area , Education ,
	round(sum(case when Loan_Status = 'Y' then 1 else '0' end),2)*100/count(*)  as Approval_rate from l_approved group by Property_Area,Education
    order by Approval_rate desc limit 1 ;

-- 25. Compare approval rate for self-employed vs non-self-employed applicants by credit history.

select self_employed , Credit_History , count(*) as total ,
	round(sum(case when Loan_status ='Y' then 1 else 0 end)*100/count(*),2)as approval_rate 
    from l_approved group by Credit_History,Self_Employed order by approval_rate desc limit 1 ;

select * from l_approved;


