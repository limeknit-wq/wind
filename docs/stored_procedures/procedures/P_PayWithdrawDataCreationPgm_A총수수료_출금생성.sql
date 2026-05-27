 

CREATE PROC [dbo].[P_PayWithdrawDataCreationPgm_A총수수료_출금생성]
/*========================================================*/
-- 작성일	:	2016.04.22
-- 작성자	:	OH.J.S
-- 수정자   :   IC,KIM
-- 설명		:	수수료 출금자료 생성 - 수수료
-- 변경이력	:	
-- 계산방식 :	
-- EXEC P_PayWithdrawDataCreationPgm_A총수수료_출금생성 '201612', '',	''
/*========================================================*/
 @ACCYYMM		AS	NVARCHAR(6)
,@ISRCORPCD		AS	NVARCHAR(10)
,@NO_REGIST		AS	NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON
 
   -- 1차수는 삭제하고 다시 밀어넣는다.
   /* delete IS_PREMIUM_WITHDRAW_ROWDATA 
     where ACCYYMM = @ACCYYMM 
	   and CD_PAYTYPE = 'A'
       and ISRCORPCD = @ISRCORPCD 
	   and PAYCHASU in ('1','6')
	*/
	--출금할 원수사별 총수수료
	 
	INSERT INTO IS_PREMIUM_WITHDRAW_ROWDATA
	(	ACCYYMM      -- 업적년월
	,	CD_PAYTYPE   -- 지급성격  A,B,C,D
	,	YN_SEND      -- 송금형태  A,B,C,D
	,	CD_COMPANY   -- 소속사코드
	,	ISRCORPCD    -- 원수사코드
	,	PAYCHASU     -- 지급차수   1,2,3,4,...
	                 -- 일련번호 
	,	WIL_PAYMENT  -- 총수수료(보낼돈)
	,   PRE_OV_PAYMENT    -- 배출이전수수료
	,   AFTER_OV_PAYMENT  -- 배출이후 수수료

	,	NO_REGIST
	,	DT_REGIST
	,	NO_MODIFY
	,	DT_MODIFY
	)
  

	SELECT	SU.ACCYYMM
	--,	    GG.본부명			AS CD_REGION
	--,		GG.지사명			AS CD_DIVISION
	--,		GG.지점명			AS CD_BRANCH
	,		'A'					AS CD_PAYTYPE
	,		'A'					AS YN_SEND 
	,		SU.CD_COMPANY
	,		SU.ISRCORPCD
	,		case when @ISRCORPCD = 'CAR' then '5' else '1' end					AS PAYCHASU

	,		SU.PAYTOTAL			AS WIL_PAYMENT		--총수수료
	,       SU.PRE_OV_PAYTOTAL  AS PRE_OV_PAYMENT   --배출이전계약 (본점+직할지점)
	,       (SU.PAYTOTAL - SU.PRE_OV_PAYTOTAL) AS AFTER_OV_PAYMENT  -- 배출이후계약

	,		@NO_REGIST
	,		GETDATE()
	,		@NO_REGIST
	,		GETDATE()

	FROM	(

	    	-- 수수료 != 0이 아닌 지사
					SELECT	AA.ACCYYMM
					,		AA.CD_COMPANY
					,		AA.ISRCORPCD
					,		AA.PAYTOTAL
					,       AA.PRE_OV_PAYTOTAL  
					FROM	(
							SELECT	T.ACCYYMM
							,		T.CD_COMPANY
							,		T.ISRCORPCD
							,		SUM(T.PAYTOTAL) AS PAYTOTAL
							,       SUM(T.PRE_OV_PAYTOTAL) AS PRE_OV_PAYTOTAL 
							FROM	(
							
									SELECT	A.ACCYYMM
									,		(case when B.지점합산여부 = 'T' then B.직할점포코드 else B.점포코드 end) AS CD_COMPANY    -- 본점합산여부체크...
									--,B.점포코드 as CD_COMPANY
									,		A.ISRCORPCD
									,		ISNULL(SUM(A.INCOMEAMT), 0) 		AS PAYTOTAL
									,       0                                   AS PRE_OV_PAYTOTAL 
									FROM	IS_INCOMEDETAIL A  (NOLOCK) -- IS_INCOMETOTAL				A
											inner join 점포마스터 B (NOLOCK)  on A.CD_COMPANY = B.점포코드
											-- INNER JOIN 점포마스터_시점별V	B ON A.CD_COMPANY = B.점포코드 AND @ACCYYMM BETWEEN 시작년월 AND 종료년월 AND B.사용여부 = 'T' 
									WHERE	A.ACCYYMM = @ACCYYMM
									AND		A.ISRCORPCD = @ISRCORPCD
									AND		A.INITEMGBCD <> 'C01'									 
									--and a.CD_COMPANY ='0000000224'
									and A.INITEMGBCD+A.INITEMCD in ( 
									         (select 
											     case when  @ISRCORPCD ='CAR' then A.INITEMGBCD+A.INITEMCD else -- 자동차일경우..
											                INITEMGBCD + INITEMCD
												 end
											  from IS_INCOMEITEMCODE  (NOLOCK) where ISRCORPCD  = A.ISRCORPCD and isnull(RPT_INITEMCD_OUT,'') = 'A' and USEYN  = 'T' )                                              
										 )
								 
									--and A.INITEMCD in (select INITEMCD from IS_INCOMEITEMCODE where ISRCORPCD  = A.ISRCORPCD and isnull(RPT_INITEMCD_OUT,'') = 'A' and USEYN  = 'T' ) -- A:수수료, T:지사수수료만 사용하는 항목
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
									,       0                   AS PRE_OV_PAYTOTAL 
									FROM	점포마스터 (NOLOCK)
									WHERE	1=1
									AND		ISNULL(도입점포코드, '') <> ''
									AND		점포코드 <> 도입점포코드

									UNION ALL -- 본점: 배출이전수수료 반영...( 계약일자가 OV기준일 이전거..) ---------------------------------
									
									SELECT	A.업적년월 AS ACCYYMM
									,		(case when B.지점합산여부 = 'T' then B.직할점포코드 else B.점포코드 end) AS CD_COMPANY    -- 본점합산여부체크...
									--,B.점포코드 as CD_COMPANY
									,		A.보험사코드 AS ISRCORPCD
									,       0 AS PAYTOTAL
									,		ISNULL(SUM(A.수수료합계), 0) 		AS PRE_OV_PAYTOTAL 
									FROM	pay_증권번호별수수료  A  (NOLOCK)  -- IS_INCOMETOTAL				A
											inner join 점포마스터 B  (NOLOCK) on A.점포코드 = B.점포코드
											-- INNER JOIN 점포마스터_시점별V	B ON A.CD_COMPANY = B.점포코드 AND @ACCYYMM BETWEEN 시작년월 AND 종료년월 AND B.사용여부 = 'T' 
									WHERE	A.업적년월 = @ACCYYMM
									AND		A.보험사코드 = @ISRCORPCD
									AND     B.배출이전계약적용 ='T'
									AND     B.직할여부 = 'T'
									AND     left(A.계약일자,6) < B.OV개시년월
									GROUP BY A.업적년월, A.보험사코드,
									         B.지점합산여부, B.직할점포코드, B.점포코드
                                    
									UNION ALL  -- 본점이외...지점합산된것들 처리,  본지점 기준으로 이하 직할지점것들을 본점으로 합산, 계약일 기준은 본점  OV개시년월.------------------

									   select  A.업적년월 AS ACCYYMM
											  ,B.직할점포코드 AS CD_COMPANY
											  ,A.보험사코드 AS ISRCORPCD 
											  ,0 AS PAYTOTAL
											  ,ISNULL(SUM(A.수수료합계), 0) 		AS PRE_OV_PAYTOTAL 
										 from pay_증권번호별수수료  A  (NOLOCK),
											  ( 
											   select a.점포코드,a.직할점포코드,b.ov개시년월
												 from 점포마스터 a  (NOLOCK)
													  inner join 점포마스터 b  (NOLOCK) on a.직할점포코드 = b.점포코드 
												where a.직할점포코드 in  (select 점포코드 from 점포마스터  (NOLOCK) where 배출이전계약적용 ='T' and 직할여부 ='T') and a.지점합산여부 ='T'
												  and a.점포코드 <> a.직할점포코드 
											  ) B
										 where A.업적년월 = @ACCYYMM
										   and A.보험사코드 = @ISRCORPCD
										   and LEFT(A.계약일자,6) < B.oV개시년월  -- 본점 OV개시년월 기준.
										   and A.점포코드 = B.점포코드 
										group by A.업적년월, A.보험사코드,B.직할점포코드
									) T
							GROUP BY T.ACCYYMM, T.CD_COMPANY, T.ISRCORPCD
							)	AA
	
					LEFT OUTER JOIN 점포_계좌정보	BB	 (NOLOCK) ON	AA.CD_COMPANY = BB.CD_COMPANY AND BB.ACC_ITEMCD = 'A01'
					LEFT OUTER JOIN 점포_계좌마스터	CC	 (NOLOCK) ON	BB.ACCOUNTNUM = CC.ACCOUNTNUM

					--  promotion(본사) => 수수료에서 뺄지 안뺄지?
					--  ISR106 ,ISR107 , ISR108, ISR110, ISR111,ISR112				  
			) SU 
			  inner join 점포마스터_시점별V GG  (NOLOCK) on SU.CD_COMPANY = GG.점포코드  and @ACCYYMM between GG.시작년월 and GG.종료년월 --and GG.점포영업유무 ='T'  --AND BB.화면표시여부 = 'T'
			  --inner join 점포마스터V GG on SU.CD_COMPANY = GG.점포코드  -- and @ACCYYMM between GG.시작년월 and GG.종료년월--AND BB.화면표시여부 = 'T'
	WHERE	SU.PAYTOTAL <> 0	--2015.09.30 김진숙	  
	ORDER BY SU.ISRCORPCD, SU.CD_COMPANY;

END
