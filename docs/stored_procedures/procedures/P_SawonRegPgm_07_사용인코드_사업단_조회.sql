/*
  인사관리 - 사용인코드 탭...
  2017.10.11 
  Ic,Kim
*/
-- exec P_SawonRegPgm_07_사용인코드조회_test 'A',N'M212273'
-- exec P_SawonRegPgm_07_사용인코드조회_test 'N',N'M212273'
-- exec P_SawonRegPgm_07_사용인코드조회_test 'F',N'M212273'
-- select * from sy_hrcode where cl_code = 'is01'
CREATE proc [dbo].[P_SawonRegPgm_07_사용인코드_사업단_조회]
@구분        varchar(1) = '', -- A:전체, N: 신코드, F:구코드
@사원코드    varchar(10) = ''
as

 set nocount on;

 -- select * from 사원_사용인코드 where 보험사코드 = 'ISR108'
 -- 삼성생명 앞에 '000' + 붙여서, 10자리 만들기...


		SELECT	A.사원코드,
				isnull(a.사용인코드,'')  AS FP코드,
			    A.보험사코드,
				a.위촉일자,
				ISNULL(a.해촉일자,'') AS 해촉일자,
				a.대표코드여부 AS 구_대표코드여부,
				CASE WHEN isnull(b.생보협회보험사,'')<>'' OR isnull(b.손보협회보험사,'')<>''  then 1 else 0 end as 대표코드여부,
				a.등록사원코드,
				a.등록일자,
				a.수정사원코드,
				a.수정일자,
				a.비고,
				a.일련번호
				,case when A.해촉일자 <= convert(varchar(8), getdate(),112) AND A.해촉일자 <> '' then 'F' else 'N' end 신구구분
		into	#temp_사용인정보
	 	FROM    사원_사용인코드_사업단 (nolock)  as a 
		left outer join 
				사원_상세2 b (nolock) 
		on		a.사원코드 = b.사원코드 
		and		(a.보험사코드 = b.생보협회보험사 OR a.보험사코드 = b.손보협회보험사)
		WHERE	A.사원코드 = @사원코드 

		if @구분 <> 'A' delete from #temp_사용인정보 where 신구구분 <> @구분 

		SELECT  @사원코드 AS 사원코드
				,isnull(B.FP코드,'')  AS FP코드,
			    A.CD_CODE AS 보험사코드,
				isnull(B.위촉일자,'')  AS 위촉일자,
				isnull(B.해촉일자,'')  AS 해촉일자,
				B.구_대표코드여부,
				B.대표코드여부,
				B.등록사원코드,
				B.등록일자,
				B.수정사원코드,
				B.수정일자,
				B.비고,
				B.일련번호
				,B.신구구분
		FROM	SY_HRCODE A (nolock)
		LEFT OUTER JOIN
				#temp_사용인정보 B
		ON		A.CD_CODE = B.보험사코드
		AND		A.CL_CODE = 'IS01'
		WHERE 	A.CL_CODE ='IS01' 
		and		A.STR_RELATION3 = 'T' 
		and		A.STR_RELATION4 = 'T'
		and		A.YN_USE = 'T'
		ORDER BY A.no_sort 
		
		

		

