
CREATE PROCEDURE [dbo].[P_데이터변경이력]
/*========================================================
-- 작성일		:	2017.02.08
-- 작성자		:	KYJUNG
-- 설명		:	사원정보 변경 이력 - 조회
-- 변경이력	:	2017.02.13 - 신계약이관탭삭제

	EXEC P_데이터변경이력 '214836','','','20150201','20170331',	'0'

	EXEC P_데이터변경이력 '','','','20161210','20161231',	'2'

	--	select * From SY_사원정보변경이력 where 변경전_사원코드 = 'M630211' order by 등록일자 DESC
	--	select * from 사원마스터V where 사원코드 = 'M630211'
===========================================================*/
@NO_EMP				AS NVARCHAR(10) = ''	-- 사원코드
,@NO_RES				AS NVARCHAR(15) = ''	-- 주민번호
,@CONTACTNO		AS NVARCHAR(20) = ''	-- 증권번호
,@ACCYYMM_S		AS NVARCHAR(8)	 = ''	-- 변경일_시작일자
,@ACCYYMM_E		AS NVARCHAR(8)	 = ''	-- 변경일_종료일자

,@TAB_INDEX			AS NVARCHAR(2)

AS
BEGIN
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
 

	IF @TAB_INDEX = '0'
	BEGIN
		--소속 이동 및 권한 변경 이력
		SELECT	HI.주민번호
		,		S1.NM_CODE			AS 변경내용						--GB_HISTORY 변경구분코드
		--,		HI.HISTORY_DATE
		,		CONVERT(NVARCHAR(8), HI.수정일자, 112)	 AS 변경일자 --HISTORY_DATE

		,		HI.변경전_사원코드		
		,		HI.변경전_사원명
		--,		B1.NM_COMPANY		AS 변경전_정산소속			--BF_NM_COMPANY
		--,		B2.NM_DEPT			AS 변경전_소속지점			--BF_NM_BRANCH
		--,		B3.BR_TEAMNAME		AS 변경전_소속팀				--BF_NM_TEAM 
				
        ,       G1.점포명				AS 변경전_정산소속
		,       G2.점포명				AS 변경전_본부
		,       G3.점포명				AS 변경전_지사
		,       G4.점포명				AS 변경전_지점
		,       G5.점포명				AS 변경전_팀
				
		,		S2.NM_CODE			AS 변경전_직책					--BF_NM_JOBRES
		,		S3.권한명				AS 변경전_권한					--BF_NM_AUTORITY
		

		,		HI.변경후_사원코드		
		,		HI.변경후_사원명
		,       A1.점포명				AS 변경후_정산소속
		,       A2.점포명				AS 변경후_본부
		,       A3.점포명				AS 변경후_지사
		,       A4.점포명				AS 변경후_지점
		,       A5.점포명				AS 변경후_팀

		--,		A1.NM_COMPANY		AS 변경후_정산소속			--AF_NM_COMPANY
		--,		A2.NM_DEPT			AS 변경후_소속지점			--AF_NM_BRANCH
		--,		A3.BR_TEAMNAME	AS 변경후_소속팀				--AF_NM_TEAM
		
		,		S4.NM_CODE			AS 변경후_직책					--AF_NM_JOBRES
		,		S5.권한명				AS 변경후_권한					--AF_NM_AUTORITY
		
		,		HI.비고
		
		,		HU.사원명				AS 변경사원  --NM_MODIFY
		
	  FROM	SY_사원정보변경이력	HI(NOLOCK) 

				--변경전
				LEFT OUTER JOIN 점포마스터 G1(NOLOCK) ON G1.점포코드 = HI.변경전_정산소속
				LEFT OUTER JOIN 점포마스터 G2(NOLOCK) ON G2.점포코드 = HI.변경전_본부
				LEFT OUTER JOIN 점포마스터 G3(NOLOCK) ON G3.점포코드 = HI.변경전_지사
				LEFT OUTER JOIN 점포마스터 G4(NOLOCK) ON G4.점포코드 = HI.변경전_지점
				LEFT OUTER JOIN 점포마스터 G5(NOLOCK) ON G5.점포코드 = HI.변경전_팀
				--LEFT OUTER JOIN F_ORG_TopDown('0000000001') FT ON HI.변경전_지점				= FT.점포코드
				--LEFT OUTER JOIN IS_ACCCOMPANY					  B1 ON HI.변경전_소속사업장코드	= B1.NM_COMPANY	--정산지점
				--LEFT OUTER JOIN OG_DEPT								  B2 ON HI.변경전_소속코드			= B2.CD_DEPT			--소속지점
				--LEFT OUTER JOIN OG_BRANCH_TEAMGROUP		  B3 ON HI.변경전_팀코드			= B3.BR_TEAMCODE	--소속팀
				
				LEFT OUTER JOIN SY_HRCODE S1(NOLOCK) ON S1.CL_CODE = 'IS92' AND HI.변경구분코드		= S1.CD_CODE
				LEFT OUTER JOIN SY_HRCODE S2(NOLOCK) ON S2.CL_CODE = 'IS10' AND HI.변경전_직책코드 = S2.CD_CODE
				LEFT OUTER JOIN SY_권한관리 S3(NOLOCK) ON HI.변경전_권한그룹 = S3.권한코드 

				--변경후
				LEFT OUTER JOIN 점포마스터 A1(NOLOCK) ON A1.점포코드 = HI.변경후_정산소속
				LEFT OUTER JOIN 점포마스터 A2(NOLOCK) ON A2.점포코드 = HI.변경후_본부
				LEFT OUTER JOIN 점포마스터 A3(NOLOCK) ON A3.점포코드 = HI.변경후_지사
				LEFT OUTER JOIN 점포마스터 A4(NOLOCK) ON A4.점포코드 = HI.변경후_지점
				LEFT OUTER JOIN 점포마스터 A5(NOLOCK) ON A5.점포코드 = HI.변경후_팀 
				--left outer join F_ORG_TopDown('0000000001') AT on HI.변경후_지점 = AT.점포코드
				--LEFT OUTER JOIN IS_ACCCOMPANY				A1	ON HI.변경후_소속사업장코드 = A1.CD_COMPANY	--정산지점
				--LEFT OUTER JOIN OG_DEPT						A2	ON HI.변경후_소속코드		 = A2.CD_DEPT		--소속지점
				--LEFT OUTER JOIN OG_BRANCH_TEAMGROUP	A3	ON	 HI.변경후_팀코드			 = A3.BR_TEAMCODE	--소속팀
				
				LEFT OUTER JOIN SY_HRCODE S4(NOLOCK) ON S4.CL_CODE = 'IS10' AND HI.변경후_직책코드 = S4.CD_CODE
				LEFT OUTER JOIN SY_권한관리 S5(NOLOCK) ON HI.변경후_권한그룹 = S5.권한코드 

				LEFT OUTER JOIN 사원마스터	 HU(NOLOCK) ON HI.수정사원코드 = HU.사원코드
		
		WHERE	-- HI.변경일자_구분코드관련일 BETWEEN @ACCYYMM_S AND @ACCYYMM_E
		    convert(varchar(8),HI.수정일자,112)  BETWEEN @ACCYYMM_S AND @ACCYYMM_E
			AND	CASE WHEN @NO_RES = '' THEN '1' ELSE HI.주민번호 END
				=	CASE WHEN @NO_RES = '' THEN '1' ELSE @NO_RES END

			AND	(
					CASE WHEN @NO_EMP = '' THEN '1' ELSE HI.변경전_사원코드 END
				=	CASE WHEN @NO_EMP = '' THEN '1' ELSE @NO_EMP END
			 OR
					CASE WHEN @NO_EMP = '' THEN '1' ELSE HI.변경후_사원코드 END
				=	CASE WHEN @NO_EMP = '' THEN '1' ELSE @NO_EMP END
					)

		ORDER BY HI.주민번호 , HI.수정일자 --HI.변경일자_구분코드관련일
		;
	END

	IF @TAB_INDEX = '1'
	BEGIN
		--계약정보 변경이력
		SELECT	CH.변경년월
			,		CONVERT(NVARCHAR(10), CH.등록일자, 112)	AS 변경일자 --MODIFY_DATE
			,		CH.증권번호
			,		S1.NM_CODE			    AS 원수사 --ISRCORPNM

			,		B1.지점명				    AS 변경전_모집인소속--BF_NM_DEPT_M 부서명(모집인)
			,		CH.변경전_모집인사번		AS 변경전_모집인사원번호
			,		CH.변경전_모집인성명		AS 변경전_모집인사원명

			,		B3.지점명				    AS 변경전_수금인소속--BF_NM_DEPT_S 부서명(수금인)
			,		CH.변경전_수금인사번		AS 변경전_수금인사원번호
			,		CH.변경전_수금인성명		AS 변경전_수금인사원명

			,		B5.지점명				    AS 변경전_계약관리소속--BF_NM_DEPT_O 부서명(계약관리)
			,		CH.변경전_계약관리사번	AS 변경전_계약관리사원번호
			,		CH.변경전_계야관리성명	AS 변경전_계약관리사원명
											    
			,		A1.지점명				    AS 변경후_모집인소속--AF_NM_DEPT_M
			,		CH.변경후_모집인사번		AS 변경후_모집인사원번호
			,		CH.변경후_모집인성명		AS 변경후_모집인사원명
			,		A3.지점명				    AS 변경후_수금인소속--AF_NM_DEPT_S
			,		CH.변경후_수금인사번		AS 변경후_수금인사원번호
			,		CH.변경후_수금인성명		AS 변경후_수금인사원명
			,		A5.지점명				    AS 변경후_계약관리소속--AF_NM_DEPT_O
			,		CH.변경후_계약관리사번	AS 변경후_계약관리사원번호
			,		CH.변경후_계약관리성명	AS 변경후_계약관리사원명
						
			,		C1.지점명					AS 변경자_소속 --NM_DEPT변경자
			,		CH.등록자ID					AS 변경자_사원번호 --등록자 NO_EMP
			,		C1.사원명			        AS 변경자_사원명 -- 한글명 NM_KORNAME
			
			,		CH.비고						AS 변경내용
		
		FROM SY_계약정보변경이력				 CH(NOLOCK)
				LEFT OUTER JOIN 사원마스터V	 B1(NOLOCK) ON CH.변경전_모집인사번 = B1.사원코드

				LEFT OUTER JOIN 사원마스터V	 B3(NOLOCK) ON CH.변경전_수금인사번 = B3.사원코드

				LEFT OUTER JOIN 사원마스터V	 B5(NOLOCK) ON CH.변경전_계약관리사번 = B5.사원코드

				LEFT OUTER JOIN 사원마스터V	 A1(NOLOCK) ON CH.변경후_모집인사번 = A1.사원코드

				LEFT OUTER JOIN 사원마스터V	 A3(NOLOCK) ON CH.변경후_수금인사번 = A3.사원코드

				LEFT OUTER JOIN 사원마스터V	 A5(NOLOCK) ON CH.변경후_계약관리사번 = A5.사원코드
				
				LEFT OUTER JOIN 사원마스터V	 C1(NOLOCK) ON CH.등록자ID = C1.사원코드

				LEFT OUTER JOIN SY_HRCODE S1(NOLOCK) ON S1.CL_CODE = 'IS01' AND CH.원수사코드 = S1.CD_CODE
				
		WHERE	CASE WHEN @CONTACTNO = '' THEN '1' ELSE CH.증권번호 END
			=	CASE WHEN @CONTACTNO = '' THEN '1' ELSE @CONTACTNO END

			AND CASE WHEN @ACCYYMM_S = '' THEN '1' ELSE CH.변경년월 END
				>=
				CASE WHEN @ACCYYMM_S = '' THEN '1' ELSE LEFT(@ACCYYMM_S, 6) END

			AND CASE WHEN @ACCYYMM_E = '' THEN '1' ELSE CH.변경년월 END
				<=
				CASE WHEN @ACCYYMM_E = '' THEN '1' ELSE LEFT(@ACCYYMM_E, 6) END

			--AND	CH.변경년월 BETWEEN LEFT(@ACCYYMM_S, 6) AND LEFT(@ACCYYMM_E, 6)

			AND	CASE WHEN @NO_EMP = '' THEN '1' ELSE CH.변경전_모집인사번 END
				=	CASE WHEN @NO_EMP = '' THEN '1' ELSE @NO_EMP END

		--AND CONVERT(NVARCHAR(8), CH.DT_REGIST, 112) BETWEEN @ACCYYMM_S AND @ACCYYMM_E
		
		ORDER BY CH.등록일자 DESC
		;
	END

	/*
	IF @TAB_INDEX = '2'
	BEGIN
		--신계약 이관 이력 : 20170213 탭삭제
		SELECT	CH.MODIFY_YYMM										
			,		CONVERT(NVARCHAR(10), CH.DT_REGIST, 112)	AS 변경일자 --MODIFY_DATE
			,		CH.CONTACTNO				AS 증권번호

			,		CH.BF_CD_BRANCH										
			,		CH.BF_NM_BRANCH			AS 변경전_소속
			,		CH.BF_CD_TEAM											
			,		CH.BF_NM_TEAM				AS 변경전_팀
			,		CH.BF_CD_COMPANY
			,		CH.BF_NM_COMPANY		AS 변경전_정산

			,		CH.AF_CD_BRANCH
			,		CH.AF_NM_BRANCH			AS 변경후_소속
			,		CH.AF_CD_TEAM
			,		CH.AF_NM_TEAM				AS 변경후_팀
			,		CH.AF_CD_COMPANY
			,		CH.AF_NM_COMPANY		AS 변경후_정산
			
			,		C1.지점명						AS 변경자_소속	--NM_DEPT
			,		CH.NO_REGIST					AS 변경자_사원번호 --NO_EMP
			,		C1.사원명						AS 변경자_사원명 --NM_KORNAME
		
		FROM	CR_NEWCONTRACT_TRANS_HIS	CH(NOLOCK) --신계약이관이력
				LEFT OUTER JOIN 계약마스터		OC(NOLOCK) ON CH.CONTACTNO = OC.증권번호
				LEFT OUTER JOIN 사원마스터v		C1(NOLOCK) ON CH.NO_REGIST	= C1.사원코드
				--LEFT OUTER JOIN 점포마스터				D1	 ON C1.CD_DEPT		= D1.CD_DEPT
		
		WHERE	CASE WHEN @CONTACTNO = '' THEN '1' ELSE CH.CONTACTNO END
			=	CASE WHEN @CONTACTNO = '' THEN '1' ELSE @CONTACTNO END

			AND	CASE WHEN @NO_EMP = '' THEN '1' ELSE OC.관리사원코드 END
			=	CASE WHEN @NO_EMP = '' THEN '1' ELSE @NO_EMP END

			AND	CONVERT(NVARCHAR(8), CH.DT_REGIST, 112) BETWEEN @ACCYYMM_S AND @ACCYYMM_E
		
		ORDER BY CONVERT(NVARCHAR(10), CH.DT_REGIST, 112) DESC
		;
	END
	*/

	IF @TAB_INDEX = '2'
	BEGIN
		--계약상태 변경 이력
		SELECT	CH.등록일자		AS 변경일시
		,		S1.NM_CODE		AS 원수사				--ISRCORPNM
		,		CH.증권번호
		,		S2.NM_CODE		AS 계약상태				--BRINPUT_STATUS
		,		C1.지점명			AS 변경자_소속			--NM_DEPT
		,		CH.등록자ID			AS 변경자_사원번호	--NO_EMP
		,		C1.사원명			AS 변경자_사원명		--NM_KORNAME
		
		FROM	SY_지사계약상태변경이력				CH(NOLOCK)
				LEFT OUTER JOIN 계약마스터		OC(NOLOCK)	ON	CH.증권번호 = OC.증권번호
				
				LEFT OUTER JOIN 사원마스터v		C1(NOLOCK)	ON	OC.관리사원코드 = C1.사원코드
				--LEFT OUTER JOIN OG_DEPT		D1	ON	C1.CD_DEPT = D1.CD_DEPT
		
				LEFT OUTER JOIN SY_HRCODE	S1(NOLOCK)	ON	S1.CL_CODE = 'IS01' AND CH.지사입력계약상태 = S1.CD_CODE
				LEFT OUTER JOIN SY_HRCODE	S2(NOLOCK)	ON	S2.CL_CODE = 'IS139' AND CH.지사입력계약상태 = S2.CD_CODE

		WHERE	CH.증권번호 = @CONTACTNO
		AND		CONVERT(NVARCHAR(8), CH.등록일자, 112) BETWEEN @ACCYYMM_S AND @ACCYYMM_E
		
		ORDER BY CH.등록일자
		;
	END

END

/*	
sp_tablespec HU_EMPLOYE_HISTORY
sp_tablespec SY_사원정보변경이력
*/
/*
*/

/*
 select * from CR_NEWCONTRACT_TRANS_HIS a
    left outer join 점포마스터 b on a.BF_CD_BRANCH = b.과거조직코드 
-- 이전조직코드 변경
  update a set BF_CD_BRANCH = b.점포코드  from CR_NEWCONTRACT_TRANS_HIS a
    left outer join 점포마스터 b on a.BF_CD_BRANCH = b.과거조직코드 
	 
  update a set BF_CD_TEAM = b.점포코드  from CR_NEWCONTRACT_TRANS_HIS a
    left outer join 점포마스터 b on a.BF_CD_TEAM = b.과거조직코드

 update a set BF_CD_COMPANY = b.점포코드  from CR_NEWCONTRACT_TRANS_HIS a
    left outer join 점포마스터 b on a.BF_CD_COMPANY = b.과거점포코드 

-- 이후조직코드변경
update a set AF_CD_BRANCH = b.점포코드  from CR_NEWCONTRACT_TRANS_HIS a
    left outer join 점포마스터 b on a.AF_CD_BRANCH = b.과거조직코드 
	 
  update a set AF_CD_TEAM = b.점포코드  from CR_NEWCONTRACT_TRANS_HIS a
    left outer join 점포마스터 b on a.AF_CD_TEAM = b.과거조직코드

 update a set AF_CD_COMPANY = b.점포코드  from CR_NEWCONTRACT_TRANS_HIS a
    left outer join 점포마스터 b on a.AF_CD_COMPANY = b.과거점포코드 
*/			 
