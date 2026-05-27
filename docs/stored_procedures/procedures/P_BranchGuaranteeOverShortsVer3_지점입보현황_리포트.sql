-- =============================================
-- Author:		S.H.J
-- Create date: 2016.12.01
-- Description:	점포입보 현황 리포트

-- EXEC P_BranchGuaranteeOverShortsVer3_지점입보현황_리포트 '201607','0000000466'
-- =============================================
CREATE PROCEDURE [dbo].[P_BranchGuaranteeOverShortsVer3_지점입보현황_리포트]
@업적년월	AS NVARCHAR(6)
,@점포코드	AS NVARCHAR(10)

AS
BEGIN
	 
	SET NOCOUNT ON;
	
	/*************************************************************************************************************************************************************************************************
	 1.메인
	*************************************************************************************************************************************************************************************************/
	-- FP재적인원 ===========================================================================================================================================================================
	SELECT	점포코드, SUM(재적수) AS 재적수 
	
	INTO	#TEMP_재적 
	
	FROM	F_재적기준_사용인코드_전체기준(convert(varchar(8),getDate(),112)) 
	WHERE	점포코드 = @점포코드 
	GROUP BY 점포코드
	-- ======================================================================================================================================================================================

	-- 직3평균월납P ====================================================================================================================================================================


	-- ======================================================================================================================================================================================

	-- 인정담보_분급잔액 ====================================================================================================================================================================
	SELECT	A.CD_BRANCH	AS 점포코드
	,		SUM(isnull(PT.PREMIUM_TOTAL, 0) - isnull(PH.DIVIED_AMOUNT, 0)) AS 미지급총액
	
	INTO	#TEMP_분급잔액
	
	FROM	BR_DIVIEDPAY_TOTALAMOUNT A
			-- 2015.12.24 분급할 수수료총액
			LEFT OUTER JOIN	(
							SELECT	NO_EMP
							,		PREMIUM_TOTAL = sum(PREMIUM_TOTAL)
							FROM	BR_DIVIEDPAY_TARGET_ROWDATA
							WHERE	YN_TARGET = 'T'
							GROUP BY NO_EMP
							) AS PT ON A.NO_EMP = PT.NO_EMP
	
			-- 2015.12.24 분할지급한 누적총액
			LEFT OUTER JOIN	(
							SELECT	NO_EMP
							,		DIVIED_AMOUNT = sum(case when PAY_YYMM = EXP_YYMM then DIVIED_AMOUNT + HOLD_AMOUNT else DIVIED_AMOUNT end)
							FROM	BR_DIVIEDPAY_HISTORY
							where	PAY_YYMM <= @업적년월
							AND		YN_FINISH = 'T'
							GROUP BY NO_EMP
							) AS PH	ON A.NO_EMP = PH.NO_EMP
	
	WHERE	A.PAY_YYMM = @업적년월
	AND		A.CD_BRANCH = @점포코드

	GROUP BY A.CD_BRANCH
	-- ======================================================================================================================================================================================



	SELECT '<![CDATA['+BR.점포명+' 점포입보 현황]]>'	AS 타이틀
    ,       '<![CDATA['+BR.단축본부명+']]>'				AS 본부
    ,       '<![CDATA['+BR.지점명+']]>'					AS 지점
    ,       SY.NM_CODE									AS 개설구분
    ,       GR.점포장									AS 지점장
    ,       BR.휴대폰									AS 핸드폰

    ,       '<![CDATA['+ CASE WHEN ISNULL(GR.지사장확약서, 'F') = 'F'
            THEN 'X' ELSE 'O' END+']]>'					AS 지사장확약서
	,		BR.설립승인일								AS 개설일자
	,		HC.재적수									AS FP				 
	,		0											AS 직3평균월납P		 

    ,       GR.확정액3분의1								AS 입보현황_확정액
    ,       GR.산출액3분의1								AS 입보현황_산출액
    ,       GR.입보총액									AS 입보현황_입보액
    ,       CASE WHEN GR.확정액3분의1 = 0 THEN 0 ELSE 
			(GR.입보총액 / GR.확정액3분의1) * 100 END	AS 입보현황_입보율
    ,       (GR.입보총액 - GR.확정액3분의1)				AS 입보현황_과부족

	,       GR.근저당권+GR.질권설정+GR.현금예치			AS 직담보_계
	,       CASE WHEN GR.입보총액 = 0 THEN 0 ELSE 
			(GR.근저당권+GR.질권설정+GR.현금예치)
			/ GR.입보총액 * 100 
			END											AS 직담보_입보액대비
	,       GR.근저당권									AS 직담보_근저당
	,       GR.질권설정									AS 직담보_질권
    ,       GR.현금예치									AS 직담보_현금예치

	,		 ISNULL(GR.회사주식,0)
			+ISNULL(GR.위험충당금잔액,0)
			+ISNULL(GR.직3평균수수료20p,0)
			+ISNULL(DC.미지급총액,0)					AS 인정담보_계				 
	,       GR.회사주식									AS 인정담보_회사주식
	,       GR.위험충당금잔액							AS 인정담보_위충금
	,       GR.직3평균수수료20p							AS 인정담보_유지수수료
	,		ISNULL(DC.미지급총액,0)						AS 인정담보_분급잔액		 

	,		'입보금 산출내역('+LEFT(@업적년월,4)+'-'+RIGHT(@업적년월,2)+')'	AS 입보금산출내역업적년월
    ,       GR.전월수수료 + GR.전전월수수료 + GR.전전전월수수료				AS 입보금_합계
    ,       GR.전월수수료													AS 입보금_전월수수료	
    ,       GR.전전월수수료													AS 입보금_전전월수수료	
    ,       GR.전전전월수수료												AS 입보금_전전전월수수료
    ,       GR.최고수수료년월												AS 입보금_최고수수료년월		
    ,       GR.최고수수료금액												AS 입보금_최고수수료금액

    FROM    BR_GUARANTEE_SHORTS_BRANCH_VER3	GR			
            LEFT OUTER JOIN 점포마스터V		BR  ON  GR.점포코드 = BR.점포코드
			LEFT OUTER JOIN SY_HRCODE		SY	ON  SY.CL_CODE='IS21' AND  GR.점포구분 = SY.CD_CODE
			LEFT OUTER JOIN #TEMP_재적		HC	ON GR.점포코드 = HC.점포코드
			LEFT OUTER JOIN #TEMP_분급잔액	DC	ON GR.점포코드 = DC.점포코드
			

    WHERE   GR.업적년월 = @업적년월
	AND		GR.점포코드 = @점포코드

	/*************************************************************************************************************************************************************************************************
	 2.채무자~근저당 담보가치
	*************************************************************************************************************************************************************************************************/
	
    SELECT  EG.채무자
	,		ISNULL(EG.공동채무자사실확인서,'')			AS 공동채무자사실확인서
	,       CONVERT(NVARCHAR(8), EG.등록일자, 112)		AS 등록일자
	,       SY2.NM_CODE									AS 종류			--EG.유효담보코드								
	,       SY4.NM_CODE									AS 담보물목적	--EG.담보목적									
	,       SY.NM_CODE									AS 담보물소유자 --EG.담보물소유자
	--,       SY3.NM_CODE									AS 담보유형		--EG.담보유형
	,		EG.설정자									AS 담보유형
	,       SY5.NM_CODE									AS 만기여부		-- EG.담보종료여부								

	,       EG.담보기간									AS 담보내용_기간	
    ,       EG.담보시작일							    AS 담보내용_시작
    ,       EG.담보종료일							    AS 담보내용_종료
	,       EG.담보액									AS 담보내용_금액	


	,       CASE WHEN   ( (
						CASE WHEN EG.유효담보코드 = 'S03' AND ISNULL( EG.매매년월, '' ) != '' THEN
						CAST(
							(   EG.매매금액 +
							(   EG.매매금액 * ( ( 0.05 / 12 ) *
							( DATEDIFF( MONTH, CONVERT( NVARCHAR(8), DATEADD( MONTH, 0, EG.매매년월 + '01'), 112), CONVERT( NVARCHAR(8), GETDATE(), 112 ) ) )
							)
							)
							) AS NUMERIC(18,0)
						)
			ELSE    0
            END
				) > (
			CASE WHEN EG.유효담보코드 = 'S03' AND ISNULL(EG.거래년월,'') != '' THEN CAST(   ( EG.거래금액 / 0.7 ) AS NUMERIC(18,0) )
			ELSE    0
			END
			)
			) THEN  (
				CASE WHEN EG.유효담보코드 = 'S03' AND ISNULL( EG.매매년월, '' ) != '' THEN
				CAST(
					(   EG.매매금액 +
					(   EG.매매금액 * ( ( 0.05 / 12 ) *
					( DATEDIFF( MONTH, CONVERT( NVARCHAR(8), DATEADD( MONTH, 0, EG.매매년월 + '01'), 112), CONVERT( NVARCHAR(8), GETDATE(), 112 ) ) )
					)
					)
					) AS NUMERIC(18,0)
					)
				ELSE    0
				END
			)
            ELSE    (
                        CASE WHEN EG.유효담보코드 = 'S03' AND ISNULL(EG.거래년월,'') != '' THEN CAST(   ( EG.거래금액 / 0.7 ) AS NUMERIC(18,0) )
                        ELSE    0
                        END
                    )
            END															AS  담보여력_싯가
    ,           (
                    CASE WHEN EG.유효담보코드 = 'S03' THEN  EG.선순위설정금액
                    ELSE 0
                    END
                )                                                       AS  담보여력_선순위
	,       (
                CASE WHEN   (
                                (
                                    CASE WHEN EG.유효담보코드 = 'S03' AND ISNULL( EG.매매년월, '' ) != '' THEN
									CAST(
										(   EG.매매금액 +
										(   EG.매매금액 * ( ( 0.05 / 12 ) *
										( DATEDIFF( MONTH, CONVERT( NVARCHAR(8), DATEADD( MONTH, 0, EG.매매년월 + '01'), 112), CONVERT( NVARCHAR(8), GETDATE(), 112 ) ) )
										)
										)
										) AS NUMERIC(18,0)
										)
                                    ELSE    0
                                    END
                                ) > (
                                        CASE WHEN EG.유효담보코드 = 'S03' AND ISNULL(EG.거래년월,'') != '' THEN CAST(   ( EG.거래금액 / 0.7 ) AS NUMERIC(18,0) )
                                        ELSE    0
                                        END
                                    )
                            ) THEN  (
                                        CASE WHEN EG.유효담보코드 = 'S03' AND ISNULL( EG.매매년월, '' ) != '' THEN
											CAST(
											(   EG.매매금액 +
											(   EG.매매금액 * ( ( 0.05 / 12 ) *
											( DATEDIFF( MONTH, CONVERT( NVARCHAR(8), DATEADD( MONTH, 0, EG.매매년월 + '01'), 112), CONVERT( NVARCHAR(8), GETDATE(), 112 ) ) )
											)
											)
											) AS NUMERIC(18,0)
											)
                                        ELSE    0
                                        END
                                    )
                ELSE    (
                            CASE WHEN EG.유효담보코드 = 'S03' AND ISNULL(EG.거래년월,'') != '' THEN CAST(   ( EG.거래금액 / 0.7 ) AS NUMERIC(18,0) )
                            ELSE    0
                            END
                        )
                END
                -
                (
                    CASE WHEN EG.유효담보코드 = 'S03' THEN  EG.선순위설정금액
                    ELSE 0
                    END
                )
            )                                                       AS  담보여력_차액

	,       (
                CASE WHEN EG.유효담보코드 = 'S03' THEN  EG.담보액
                ELSE 0
                END
            )                                                       AS  과부족_당사담보
    ,       (
                CASE WHEN   (
                                (
                                    CASE WHEN EG.유효담보코드 = 'S03' AND ISNULL( EG.매매년월, '' ) != '' THEN
                                                                                                                CAST(
                                                                                                                        (   EG.매매금액 +
                                                                                                                            (   EG.매매금액 * ( ( 0.05 / 12 ) *
                                                                                                                                                   ( DATEDIFF( MONTH, CONVERT( NVARCHAR(8), DATEADD( MONTH, 0, EG.매매년월 + '01'), 112), CONVERT( NVARCHAR(8), GETDATE(), 112 ) ) )
                                                                                                                                                 )
                                                                                                                            )
                                                                                                                        ) AS NUMERIC(18,0)
                                                                                                                    )
                                    ELSE    0
                                    END
                                ) > (
                                        CASE WHEN EG.유효담보코드 = 'S03' AND ISNULL(EG.거래년월,'') != '' THEN CAST(   ( EG.거래금액 / 0.7 ) AS NUMERIC(18,0) )
                                        ELSE    0
                                        END
                                    )
                            ) THEN  (
                                        CASE WHEN EG.유효담보코드 = 'S03' AND ISNULL( EG.매매년월, '' ) != '' THEN
                                                                                                                    CAST(
                                                                                                                            (   EG.매매금액 +
                                                                                                                                (   EG.매매금액 * ( ( 0.05 / 12 ) *
                                                                                                                                                       ( DATEDIFF( MONTH, CONVERT( NVARCHAR(8), DATEADD( MONTH, 0, EG.매매년월 + '01'), 112), CONVERT( NVARCHAR(8), GETDATE(), 112 ) ) )
                                                                                                                                                     )
                                                                                                                                )
                                                                                                                            ) AS NUMERIC(18,0)
                                                                                                                        )
                                        ELSE    0
                                        END
                                    )
                ELSE    (
                            CASE WHEN EG.유효담보코드 = 'S03' AND ISNULL(EG.거래년월,'') != '' THEN CAST(   ( EG.거래금액 / 0.7 ) AS NUMERIC(18,0) )
                            ELSE    0
                            END
                        )
                END
                -
                (
                    CASE WHEN EG.유효담보코드 = 'S03' THEN  EG.선순위설정금액
                    ELSE 0
                    END
                )
            )
            -
            (
                CASE WHEN EG.유효담보코드 = 'S03' THEN  EG.담보액
                ELSE 0
                END
            )                                                       AS  과부족_차액

    FROM    BR_EFFECTIVE_GUARANTEE				EG	(NOLOCK)
			LEFT OUTER JOIN 점포마스터			BR  (NOLOCK)	ON EG.점포코드   = BR.점포코드
			LEFT OUTER JOIN SY_HRCODE			SY				ON SY.CL_CODE='IS114'	AND EG.담보물소유자 = SY.CD_CODE
			LEFT OUTER JOIN SY_HRCODE			SY2				ON SY2.CL_CODE='IS68'	AND EG.유효담보코드 = SY2.CD_CODE
			LEFT OUTER JOIN SY_HRCODE			SY3				ON SY3.CL_CODE='IS115'	AND EG.담보유형 = SY3.CD_CODE
			LEFT OUTER JOIN SY_HRCODE			SY4				ON SY4.CL_CODE='IS158'	AND EG.담보목적 = SY4.CD_CODE
			LEFT OUTER JOIN SY_HRCODE			SY5				ON SY5.CL_CODE='IS173'	AND EG.담보종료여부 = SY5.CD_CODE


    WHERE   EG.점포코드 = @점포코드
	AND		EG.담보종료여부 NOT IN ('A','T') -- 만기, 경매완료 제외

	/*************************************************************************************************************************************************************************************************
	 3.근저당설정내역~담보물특이사항
	*************************************************************************************************************************************************************************************************/
	
    SELECT  EG.담보순위				AS 근저당_담보순위
    ,       EG.선순위설정금액		AS 근저당_선순위설정금액


    ,       EG.매매년월				AS 매매가_년월											
    ,       EG.매매금액				AS 매매가_금액
	,       CASE WHEN EG.유효담보코드 = 'S03' AND ISNULL( EG.매매년월, '' ) != '' THEN
            CAST(
					(   EG.매매금액 +
					(   EG.매매금액 * ( ( 0.05 / 12 ) *
					( DATEDIFF( MONTH, CONVERT( NVARCHAR(8), DATEADD( MONTH, 0, EG.매매년월 + '01'), 112), CONVERT( NVARCHAR(8), GETDATE(), 112 ) ) ) ) )
				) AS NUMERIC(18,0)
                                                                                                )
            ELSE    0
            END                                         AS 매매가_환산가

    ,       EG.거래년월									AS 공시지가_년월
    ,       EG.거래금액									AS 공시지가_금액
	,       CASE WHEN EG.유효담보코드 = 'S03' AND ISNULL(EG.거래년월,'') != '' THEN CAST(   ( EG.거래금액 / 0.7 ) AS NUMERIC(18,0) )
            ELSE    0
            END                                         AS 공시지가_환산가

	 ,      '<![CDATA['+EG.담보내용+']]>'				AS 담보물특이사항

   
    
    FROM    BR_EFFECTIVE_GUARANTEE				EG	(NOLOCK)
			LEFT OUTER JOIN 점포마스터			BR  (NOLOCK)	ON EG.점포코드   = BR.점포코드

    WHERE   EG.점포코드 = @점포코드
	AND		EG.담보종료여부 NOT IN ('A','T') -- 만기, 경매완료 제외
 

END

