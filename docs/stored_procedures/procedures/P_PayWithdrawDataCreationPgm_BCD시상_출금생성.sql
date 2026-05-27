  

CREATE PROC [dbo].[P_PayWithdrawDataCreationPgm_BCD시상_출금생성]
/*========================================================*/
-- 작성일   :	2016.04.22
-- 작성자	:	OH.J.S
-- 수정자   :   IC,kim
-- 설명		:	수수료 출금자료 생성 - 지사시상(B),FP시상(C),지역시상(D)
-- 변경이력 :   
-- EXEC P_PayWithdrawDataCreationPgm_BCD시상_출금생성 '201510', 'ISR108',	'B',''
/*========================================================*/
 @ACCYYMM       AS  NVARCHAR(6) = ''
,@ISRCORPCD     AS  NVARCHAR(10) = ''
,@CD_PAYTYPE    as  nvarchar(1) = ''  -- B:지사시상, C:fp시상, D:지역시상
,@NO_REGIST		AS	NVARCHAR(10) = ''
AS

BEGIN
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

  -- select * from IS_PREMIUM_WITHDRAW_ROWDATA where ACCYYMM='201510' and CD_PAYTYPE = 'C' and ISRCORPCD = 'ISR207'
  -- delete from IS_PREMIUM_WITHDRAW_ROWDATA where ACCYYMM='201510' and CD_PAYTYPE = 'C' and ISRCORPCD = 'ISR207'

 declare @PAYCHASU char(1)=''
 if(@CD_PAYTYPE ='B') set @PAYCHASU = '2'
 if(@CD_PAYTYPE ='C') set @PAYCHASU = '3'
 if(@CD_PAYTYPE ='D') set @PAYCHASU = '4'
  

	--출금할 원수사별 지사시상	 
	INSERT INTO IS_PREMIUM_WITHDRAW_ROWDATA
	(	ACCYYMM
	,	CD_PAYTYPE
	,	YN_SEND
	,	CD_COMPANY
	,	ISRCORPCD
	,	PAYCHASU

	,	WIL_PAYMENT
	,   AFTER_OV_PAYMENT

	,	NO_REGIST
	,	DT_REGIST
	,	NO_MODIFY
	,	DT_MODIFY
	)
	 


    SELECT  SU.ACCYYMM
	,		@CD_PAYTYPE					AS CD_PAYTYPE
	,		'A'					AS YN_SEND
	,		SU.CD_COMPANY
	,		SU.ISRCORPCD
	,		@PAYCHASU					AS PAYCHASU

	,		SU.PAYTOTAL			AS WIL_PAYMENT		--총수수료
	,		SU.PAYTOTAL			AS WIL_PAYMENT		--총수수료

	,		@NO_REGIST
	,		GETDATE()
	,		@NO_REGIST
	,		GETDATE()

    FROM    (


            SELECT  A.ACCYYMM
            ,       A.CD_COMPANY
            ,       A.ISRCORPCD
            ,       ISNULL(SUM(A.PAYTOTAL), 0)  AS PAYTOTAL
            FROM    (


                    SELECT  A.ACCYYMM
                    ,       B.직할점포코드        AS CD_COMPANY
                    ,       A.ISRCORPCD

                    ,       isnull(SUM(A.INCOMEAMT),0) AS PAYTOTAL

                    FROM    IS_INCOMEDETAIL         A  (NOLOCK)
                            INNER JOIN 점포마스터   B  (NOLOCK) ON A.CD_COMPANY = B.점포코드 
                    WHERE   A.ACCYYMM = @ACCYYMM
                    AND     A.ISRCORPCD =  @ISRCORPCD
                    AND     A.CD_COMPANY <> '0000000001'  -- AAAA
                    AND     A.INITEMGBCD IN ('C02','C03')
					and     A.INITEMGBCD+A.INITEMCD  in (select INITEMGBCD+INITEMCD from IS_INCOMEITEMCODE  (NOLOCK) where ISRCORPCD  = @ISRCORPCD and RPT_INITEMCD_OUT = @CD_PAYTYPE )
                    -- AND     B.폐점여부 ='T'
                    GROUP BY    A.ACCYYMM
                    ,           B.직할점포코드
                    ,           A.ISRCORPCD
                    HAVING  SUM(A.INCOMEAMT) <> 0



                    UNION ALL
					--배출지사 지사의 실적이 없어도 추가하기 위해
					SELECT	 @ACCYYMM			AS ACCYYMM
							,		도입점포코드		AS CD_COMPANY
							,		@ISRCORPCD			AS ISRCORPCD
						    ,		0					AS PAYTOTAL
					FROM	점포마스터 (NOLOCK) 
					WHERE	1=1
					  AND		ISNULL(도입점포코드, '') <> ''
					  AND		점포코드 <> 도입점포코드
                    )                           A
                    left outer JOIN 점포변경이력V  (NOLOCK)     B   ON A.CD_COMPANY = B.점포코드 and @ACCYYMM  between B.시작년월 and B.종료년월
            WHERE   1=1
            GROUP BY A.ACCYYMM, A.CD_COMPANY, A.ISRCORPCD
            --HAVING SUM(A.PAYTOTAL) <> 0
			)								SU
			--LEFT OUTER JOIN IS_ACCCOMPANY	AC	ON	SU.CD_COMPANY = AC.CD_COMPANY
			--LEFT OUTER JOIN OG_DEPT			BR	ON	AC.CD_DEPT = BR.CD_DEPT
			--LEFT OUTER JOIN OG_DEPT			DV	ON	BR.CD_DIVISION = DV.CD_DEPT 
			--LEFT OUTER JOIN OG_DEPT			RG	ON	DV.CD_DIVISION = RG.CD_DEPT
	--WHERE	SU.PAYTOTAL <> 0	--2015.09.30 김진숙
	--ORDER BY SU.ISRCORPCD, SU.CD_COMPANY
	;

END

