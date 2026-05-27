/*
  인사관리 - 사용인코드 탭...
  2017.10.11 
  Ic,Kim
*/
create proc [dbo].[P_SawonRegPgm_07_사용인코드_사업단_조회_백업_20220225]
@구분        varchar(1) = '',
@사원코드    varchar(10) = ''
as

 set nocount on;

 -- select * from 사원_사용인코드 where 보험사코드 = 'ISR108'
 -- 삼성생명 앞에 '000' + 붙여서, 10자리 만들기...

 if @구분 = 'A'  -- 전체
		SELECT
				@사원코드  사원코드,
				--case when (d.CD_CODE ='ISR108' and isnull(a.사용인코드,'') <> '') then replicate('0',10-len(a.사용인코드))+a.사용인코드 else  a.사용인코드 end AS FP코드,
				a.사용인코드  AS FP코드,
			    d.CD_CODE 보험사코드,
				a.위촉일자,
				ISNULL(a.해촉일자,'') AS 해촉일자,
				a.대표코드여부 AS 구_대표코드여부,
				CASE WHEN isnull(b.생보협회보험사,'')<>'' OR isnull(b.손보협회보험사,'')<>''  then 1 else 0 end as 대표코드여부,
			--	b.생보협회보험사,
			--	b.손보협회보험사,
				--c.점포명 as 모집기관,
				--a.정산점포코드,
				a.등록사원코드,
				a.등록일자,
				a.수정사원코드,
				a.수정일자,
				a.비고,
				a.일련번호
	 	FROM    SY_HRCODE d
				left outer join 사원_사용인코드_사업단 (nolock)  as a on d.CD_CODE = a.보험사코드 and a.사원코드 = @사원코드
				left outer join 사원_상세2 b (nolock) on a.사원코드 = b.사원코드 and (a.보험사코드 = b.생보협회보험사 OR a.보험사코드 = b.손보협회보험사)
		WHERE 	d.CL_CODE ='IS01' and d.STR_RELATION3='T' and d.STR_RELATION4='T' and d.YN_USE = 'T'
		order by d.no_sort -- d.num_relation3 -- 보험사코드

if @구분 = 'N'  -- 위촉만...

	select     @사원코드 사원코드,
				--case when (d.CD_CODE ='ISR108' and isnull(a.사용인코드,'') <> '') then replicate('0',10-len(a.사용인코드))+a.사용인코드 else  a.사용인코드 end AS FP코드,
				a.사용인코드  AS FP코드,
				d.CD_CODE 보험사코드,
				a.위촉일자,
				ISNULL(a.해촉일자,'') AS 해촉일자,
				a.대표코드여부 AS 구_대표코드여부, 
				CASE WHEN isnull(b.생보협회보험사,'')<>'' OR isnull(b.손보협회보험사,'')<>''  then 1 else 0 end as 대표코드여부,
				--c.점포명 as 모집기관,
				--a.정산점포코드,
				a.등록사원코드,
				a.등록일자,
				a.수정사원코드,
				a.수정일자,
				a.비고,
				a.일련번호
		FROM    SY_HRCODE d
				left outer join 사원_사용인코드_사업단 a(nolock) on d.CD_CODE = a.보험사코드 and a.사원코드 =  @사원코드 
				   and convert(varchar(8),getdate(),112) between 위촉일자 and (case when isnull(해촉일자,'') ='' then '99991231' else 해촉일자 end)    
				left outer join 사원_상세2 b (nolock) on a.사원코드 = b.사원코드 and (a.보험사코드 = b.생보협회보험사 OR a.보험사코드 = b.손보협회보험사)
		WHERE 	d.CL_CODE ='IS01' and d.STR_RELATION3='T' and d.STR_RELATION4='T'  and d.YN_USE = 'T'
		order by d.no_sort  -- d.num_relation3 -- 보험사코드
		
		

if @구분 = 'F'  -- 해촉...
		SELECT
				@사원코드 사원코드,
				--case when d.CD_CODE ='ISR108' then replicate('0',10-len(a.사용인코드))+a.사용인코드 else  a.사용인코드 end AS FP코드,
				a.사용인코드  AS FP코드,
				d.CD_CODE 보험사코드,
				a.위촉일자,
				ISNULL(a.해촉일자,'') AS 해촉일자,
				
				a.대표코드여부 AS 구_대표코드여부, 
				CASE WHEN isnull(b.생보협회보험사,'')<>'' OR isnull(b.손보협회보험사,'')<>''  then 1 else 0 end as 대표코드여부,				--c.점포명 as 모집기관,
				--a.정산점포코드,
				a.등록사원코드,
				a.등록일자,
				a.수정사원코드,
				a.수정일자,
				a.비고,
				a.일련번호
		FROM    SY_HRCODE d
				inner join 사원_사용인코드_사업단 a(nolock) on d.CD_CODE = a.보험사코드 and a.사원코드 =  @사원코드 
				   and isnull(a.해촉일자,'') not in ('','99991231') 
				left outer join 사원_상세2 b (nolock) on a.사원코드 = b.사원코드 and (a.보험사코드 = b.생보협회보험사 OR a.보험사코드 = b.손보협회보험사)
				--left outer join SY_HRCODE d on a.보험사코드 = d.CD_CODE and d.CL_CODE ='IS01' and d.STR_RELATION3='T' and d.STR_RELATION4='T'
				--INNER JOIN 사원마스터 as b(nolock) on b.사원코드 = a.사원코드 
				--LEFT OUTER JOIN 점포마스터 as c(nolock) on c.점포코드 = a.정산점포코드		
		WHERE 	d.CL_CODE ='IS01' and d.STR_RELATION3='T' and d.STR_RELATION4='T'  and d.YN_USE = 'T'
		order by d.no_sort  -- d.num_relation3 -- 보험사코드
