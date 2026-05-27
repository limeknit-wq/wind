 

CREATE PROC [dbo].[P_출금생성]
/*========================================================*/
-- 작성일	:	2016.04.22
-- 작성자	:	OH.J.S
-- 수정자   :   IC,KIM
-- 설명		:	수수료 출금자료 생성 - 수수료
-- 변경이력	:	
-- 계산방식 :	
-- EXEC P_출금생성 '201603', 'ISR114',	''
/*========================================================*/
 @ACCYYMM		AS	NVARCHAR(6)
,@ISRCORPCD		AS	NVARCHAR(10)
,@NO_REGIST		AS	NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON
  
 
	SELECT	SU.ACCYYMM
	--,	    GG.본부명			AS CD_REGION
	--,		GG.지사명			AS CD_DIVISION
	--,		GG.지점명			AS CD_BRANCH
	,		'A'					AS CD_PAYTYPE
	,		'A'					AS YN_SEND 
	,		SU.CD_COMPANY
	,		SU.ISRCORPCD
	,		'1'					AS PAYCHASU

	,		SU.PAYTOTAL			AS WIL_PAYMENT		--총수수료

	,		@NO_REGIST
	,		GETDATE()
	,		@NO_REGIST
	,		GETDATE()

	FROM	(


			SELECT	AA.ACCYYMM
			,		AA.CD_COMPANY
			,		AA.ISRCORPCD
			,		AA.PAYTOTAL   -- - (CASE WHEN AA.PROMOTION_YN = 'Y' THEN ISNULL(DD.S_PROMOTION, 0) ELSE 0 END) - ISNULL(EE.S_PROMOTION, 0)  AS PAYTOTAL
			FROM	(
					-- 수수료 != 0이 아닌 지사
					SELECT	AA.ACCYYMM
					,		AA.CD_COMPANY
					,		AA.ISRCORPCD
					,		AA.PAYTOTAL 
					FROM	(
							SELECT	T.ACCYYMM
							,		T.CD_COMPANY
							,		T.ISRCORPCD
							,		SUM(T.PAYTOTAL) AS PAYTOTAL
							FROM	(

									SELECT	A.ACCYYMM
									,		(case when B.지점합산여부 = 'T' then B.직할점포코드 else B.점포코드 end) AS CD_COMPANY    -- 본점합산여부체크...
									--,B.점포코드 as CD_COMPANY
									,		A.ISRCORPCD
									,		ISNULL(sum(A.INCOMEAMT), 0) 		AS PAYTOTAL  
								 
									FROM	IS_INCOMEDETAIL A (NOLOCK) -- IS_INCOMETOTAL				A
											inner join 점포마스터 b (NOLOCK) on A.CD_COMPANY = B.점포코드
											-- left outer JOIN 점포마스터_시점별V	B ON A.CD_COMPANY = B.점포코드 AND '201603' BETWEEN 시작년월 AND 종료년월 AND B.사용여부 = 'T' 
									WHERE	A.ACCYYMM = '201603'
									AND		A.ISRCORPCD = 'ISR114'
									AND		A.INITEMGBCD <> 'C01'									 
									--and a.CD_COMPANY ='0000000224'
									and     A.INITEMCD in (select INITEMCD from IS_INCOMEITEMCODE (NOLOCK) where ISRCORPCD  = A.ISRCORPCD and isnull(RPT_INITEMCD_OUT,'') = 'A' and USEYN  = 'T' ) -- A:수수료, T:지사수수료만 사용하는 항목
									--AND		A.SENDYN = 'F'					--조건(송금완료되지 않은 데이터만)
									AND		A.CD_COMPANY not in ('0000000001','0000000010') -- 'AAAA'  AND		A.CD_COMPANY <> 'AAKG'  -- select * from 점포마스터 where 과거점포코드 in ('AAAA','AAKG')
								
								
								
									GROUP BY	A.ACCYYMM
									,           B.지점합산여부
									,           B.직할점포코드
 									,			B.점포코드   -- BJ_COMPANY				-- 본점으로 GROUP 시킨다.
									,			A.ISRCORPCD


									HAVING	ISNULL(SUM(A.INCOMEAMT), 0)  <> 0 


									 

									UNION ALL
									--배출지사 지사의 실적이 없어도 추가하기 위해
									SELECT  @ACCYYMM			AS ACCYYMM
									,		도입점포코드		AS CD_COMPANY
									,		@ISRCORPCD			AS ISRCORPCD
									,		0					AS PAYTOTAL
									FROM	점포마스터 (NOLOCK)
									WHERE	1=1
									AND		ISNULL(도입점포코드, '') <> ''
									AND		점포코드 <> 도입점포코드
									) T
							GROUP BY T.ACCYYMM, T.CD_COMPANY, T.ISRCORPCD
							)	AA

							LEFT OUTER JOIN	(
											SELECT	A.점포코드
											,		A.점포구분
											,		A.지사등급
											,		A.CD_YEAR
											,		ISNULL(B.리쿠르팅비율, 0)	AS RECR_RATE
											,		ISNULL(B.캠페인비율, 0)	AS CAMP_RATE
											,		ISNULL(A.평가공제율, 0)	AS EVAL_RATE
											FROM	(
													SELECT	점포코드
													,		지사등급
													,		CD_YEAR		=	CASE WHEN ISDATE(ISNULL(ov개시년월, '')+'01') = 1 
																			THEN	CASE
																					WHEN DATEDIFF(MONTH	, CONVERT(DATETIME, SUBSTRING(ov개시년월, 1, 4) + '-' + SUBSTRING(ov개시년월, 5, 2) + '-01', 120)
																								, CONVERT(DATETIME, SUBSTRING(@ACCYYMM, 1, 4) + '-' + SUBSTRING(@ACCYYMM, 5, 2) + '-01', 120)
																								) + 1 BETWEEN 1 AND 24
																					THEN 1
																					WHEN DATEDIFF(MONTH	, CONVERT(DATETIME, SUBSTRING(ov개시년월, 1, 4) + '-' + SUBSTRING(ov개시년월, 5, 2) + '-01', 120)
																								, CONVERT(DATETIME, SUBSTRING(@ACCYYMM, 1, 4) + '-' + SUBSTRING(@ACCYYMM, 5, 2) + '-01', 120)
																								) + 1 BETWEEN 25 AND 48
																					THEN 2
																					WHEN DATEDIFF(MONTH	, CONVERT(DATETIME, SUBSTRING(ov개시년월, 1, 4) + '-' + SUBSTRING(ov개시년월, 5, 2) + '-01', 120)
																								, CONVERT(DATETIME, SUBSTRING(@ACCYYMM, 1, 4) + '-' + SUBSTRING(@ACCYYMM, 5, 2) + '-01', 120)
																								) + 1 BETWEEN 49 AND 60
																					THEN 3
																					ELSE 4
																					END
																			ELSE 1
																			END	
													,		점포구분 
													,		평가공제율		
													FROM	점포마스터
													)	A
													-- LEFT OUTER JOIN IS_RECRUITRATE_FER_GRADE B	ON	A.지사등급 = B.GR_COMPANY AND A.CD_YEAR = B.CD_YEAR
													LEFT OUTER JOIN 점포_경과차별리쿠르팅비율 B ON A.지사등급 = B.점포등급코드 AND A.CD_YEAR = B.경과차년도코드 AND @ACCYYMM BETWEEN B.시작년월 AND B.종료년월 
											)	AC	ON	AA.CD_COMPANY = AC.점포코드
					WHERE	1=1
					) AA
									
					LEFT OUTER JOIN 점포_계좌정보	BB	ON	AA.CD_COMPANY = BB.CD_COMPANY AND BB.ACC_ITEMCD = 'A01'
					LEFT OUTER JOIN 점포_계좌마스터	CC	ON	BB.ACCOUNTNUM = CC.ACCOUNTNUM

					--  promotion(본사) => 수수료에서 뺄지 안뺄지?
					--  ISR106 ,ISR107 , ISR108, ISR110, ISR111,ISR112				  
			) SU 
			 -- inner join 점포마스터_시점별V GG on SU.CD_COMPANY = GG.점포코드  and @ACCYYMM between GG.시작년월 and GG.종료년월--AND BB.화면표시여부 = 'T'
			  --inner join 점포마스터V GG on SU.CD_COMPANY = GG.점포코드  -- and @ACCYYMM between GG.시작년월 and GG.종료년월--AND BB.화면표시여부 = 'T'
	WHERE	SU.PAYTOTAL <> 0	--2015.09.30 김진숙	  
	ORDER BY SU.ISRCORPCD, SU.CD_COMPANY
	;

END

 
