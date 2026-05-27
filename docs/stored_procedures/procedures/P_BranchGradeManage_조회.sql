-- =============================================
-- Author:		IC,KIM
-- Create date: 2016.04.27
-- Description:	지사등급조회..
-- P_BranchGradeManage_조회 '0000000001','T', 'T','201611'
-- =============================================
CREATE PROCEDURE [dbo].[P_BranchGradeManage_조회]
  @점포코드     varchar(10) = '', 
  @직할여부     varchar(1) = 'T',  -- 본점만(T), 지점까지(F)
  @사용여부     varchar(1) = '' ,  -- '' 전체, T, F
  @업적년월     varchar(6) = ''
AS
BEGIN

	SET NOCOUNT ON;

	 if (@사용여부 ='A')  set @사용여부 =''
     if (@사용여부 is null )  set @사용여부 =''

    select  *,
        case
		  when AA.차월수 <= 24 then 'K5'
		  when AA.차월수 >= 25 and AA.차월수 <= 48 then 'K6'
		  when AA.차월수 >= 49 and AA.차월수 <= 60 then 'K7'
		  when AA.차월수 >= 61 then 'K8'
		  else 'K5'
		end as 차월적용등급
	 from (
	
	   select a.점포코드,a.점포명,a.본부명,a.지사명,a.지점명,a.지사등급,a.평가공제율,a.점포구분, isnull(dbo.UFN_GET_NMCODE('IS21', a.점포구분),'') 점포구분명,
	          (case when a.심사대상유무='T' then '1' else '0' end) as 심사대상유무,
	          a.도입점포코드, '' 도입점포명, --(select 점포명 from 점포마스터 where 점포코드 = a.도입점포코드) 도입점포명,
	
			  '' 회사코드,a.ov개시년월,
	
			  (case when a.사용여부='T' then '1' else '0' end) 사용여부,a.직할점포코드, 
			  --select 점포명 from 점포마스터 where 점포코드 = a.직할점포코드) 직할점포명,
			  c.점포명 as 직할점포명,
			  '' 연결부서,
			  (case when a.수수료대상유무  ='T' then '1' else '0' end) as 수수료대상유무,
			  (case when a.소득정산대상유무='T' then '1' else '0' end) 소득정산대상유무,
			  (case when a.화면표시여부    ='T' then '1' else '0' end) as 화면표시여부 ,
	          
			  a.승감격여부, a.승감격일자,
			  a.순서1,a.순서2,a.순서3,
			  (case when isnull(a.직할여부,'')    ='T' then '1' else '0' end) as 직할여부,
			  (case when isnull(a.지점합산여부,'')='T' then '1' else '0' end) as 지점합산여부,
			  DATEDIFF(MONTH	, CONVERT(DATETIME, SUBSTRING(a.ov개시년월, 1, 4) + '-' + SUBSTRING(a.ov개시년월, 5, 2) + '-01', 120)
								, CONVERT(DATETIME, SUBSTRING(@업적년월, 1, 4) + '-' + SUBSTRING(@업적년월, 5, 2) + '-01', 120)) + 1 as 차월수  
	     from 점포마스터_시점별v a 
		      inner join F_ORG_TopDown(@점포코드) b on a.점포코드 = b.점포코드  
	          left outer join 점포마스터 c on c.점포코드 = a.직할점포코드
		where a.점포코드 not in ('0000000001','0000000010')  
		  and isnull(a.사용여부,'') like @사용여부+'%'
		  and isnull(a.지사등급,'') <> '' 
		  and (a.직할여부 = 'T' or a.직할여부 = @직할여부)
	      and @업적년월 between a.시작년월 and a.종료년월

	 ) AA 

  order by 순서3  
END

