-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[P_BranchGuaranteeOverShortsFP입보_배치]
@업적년월			AS  NVARCHAR(6)
, @점포코드				AS	NVARCHAR(10)
--    @CD_REGION			AS  NVARCHAR(10)    --지역
--,   @CD_DIVISION		AS  NVARCHAR(10)    --지사
--,   @CD_BRANCH			AS  NVARCHAR(10)    --지점
,   @MODE				AS  NVARCHAR(2)
AS

DECLARE @P1_MON			AS  NVARCHAR(6)
,       @P2_MON			AS  NVARCHAR(6)
,       @P3_MON			AS  NVARCHAR(6)
,       @P24_MON		AS  NVARCHAR(6)
,       @P38_MON		AS  NVARCHAR(6)
;

BEGIN
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

	DECLARE @업적년월_이관용	AS NVARCHAR(6);

    SET @P24_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -24, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);   --2015.12.14
    SET @P38_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -38, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
    SET @업적년월 = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -1, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);

    SET @P1_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -1, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
    SET @P2_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -2, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
    SET @P3_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -3, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);

	SET @업적년월_이관용 = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, 1, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);

	SET @업적년월_이관용 = CASE WHEN @업적년월_이관용 > '201702' THEN @업적년월 ELSE @업적년월_이관용 END

		DECLARE @본부코드 NVARCHAR(10)	=	''
		DECLARE @지사코드 NVARCHAR(10)	=	''
		DECLARE @지점코드 NVARCHAR(10)	=	''
		DECLARE @점포레벨 NVARCHAR(1)	=	''


		SELECT @점포레벨 = 점포레벨 FROM 점포마스터 WHERE 점포코드 = @점포코드

/*
		IF @점포레벨 = '0'
			BEGIN
				SET @본부코드 = ''
				SET @지사코드 = ''
				SET @지점코드 = ''
			END
		ELSE IF @점포레벨 = '2'
			BEGIN
				SET @본부코드 = @점포코드
				SET @지사코드 = ''
				SET @지점코드 = ''
			END
		ELSE IF @점포레벨 = '4'
			BEGIN
				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
				SET @지사코드 = @점포코드
				SET @지점코드 = ''
			END
		ELSE IF @점포레벨 = '5'
			BEGIN
				SELECT @지사코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @지사코드
				SET @지점코드 = @점포코드
			END
*/

    IF @MODE = 'N'
    BEGIN
        --기등록건 삭제
        DELETE  GT
        FROM    BR_GUARANTEE_SHORTS_BRANCH_FP입보			GT  WITH(NOLOCK)
                --LEFT OUTER JOIN 점포마스터				BR  WITH(NOLOCK)    ON  GT.점포코드 = BR.점포코드
                --LEFT OUTER JOIN 점포마스터				DV  WITH(NOLOCK)    ON  BR.직상점포코드 = DV.점포코드
                --LEFT OUTER JOIN 점포마스터				RG  WITH(NOLOCK)    ON  DV.직상점포코드 = RG.점포코드
				INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) BB ON GT.점포코드 = BB.점포코드

        WHERE   GT.업적년월 = @업적년월

        --AND		(len(@본부코드)=0 OR RG.점포코드 = @본부코드)
		--AND		(len(@지사코드)=0 OR DV.점포코드 = @지사코드)
		--AND		(len(@지점코드)=0 OR BR.점포코드 = @지점코드)
        ;

        INSERT INTO BR_GUARANTEE_SHORTS_BRANCH_FP입보
        (   업적년월
        ,   점포코드
        ,   본점여부
        ,   점포구분
        ,   점포장
        ,   지사장확약서
        ,   설립승인일
        ,   영업월

        ,   확정액3분의1
        ,   산출액3분의1
        ,   입보총액
        ,   입보율
        ,   과부족3분의1

        ,   전월수수료
        ,   전전월수수료
        ,   전전전월수수료
        ,   직3평균수수료
        ,   당월예상수수료

        ,   최고수수료년월
        ,   최고수수료금액

        ,   근저당권
        ,   근저당과부족
        ,   질권설정
        ,   현금예치
        ,   회사주식
		,   미지급총액

        ,   위험충당금
        ,   위험충당금환급
        ,   위험충당금잔액
        ,   직3평균수수료20p

        ,   협회등록지점담보합계
        ,   협회미등록지점담보합계

        )
        SELECT  업적년월        =   @업적년월
        ,       점포코드			=   RD.점포코드
        ,       본점여부			=   MAX(RD.본점여부)
        ,       점포구분			=   MAX(RD.점포구분)
        ,       점포장				=   MAX(RD.점포장)
        ,       지사장확약서		=   MAX(RD.지사장확약서)
        ,       설립승인일			=   MAX(RD.설립승인일)
        ,       영업월				=   MAX(RD.영업월)

        --2016.05.18 전산개발요청 2506 박종규 차장
        --  확정액 : 백만단위로 올림
        --,       확정액3분의1		=   ROUND(SUM(RD.확정액3분의1), -6)
		--								+ ROUND(ABS(SUM(RD.근저당과부족)), -6)
		--2016.07.19		전산개발요청 2538 박종규 차장
        --  확정액=총수수료-자동차수수료
        ,       확정액3분의1        =   ROUND(SUM(RD.확정액3분의1), -6)
        ,       산출액3분의1		=   ROUND(SUM(RD.산출액3분의1), -6)
        --,       입보총액			=   ROUND(SUM(RD.입보총액), -6)
		--2016.07.19		전산개발요청 2538 박종규 차장
		--변경후 : 직담보+인정담보-(근저당 과부족금액중 마이너스 금액)
		--*마이너스 금액이 설정액보다 큰 경우 설정액만 마이너스 (즉 설정액이 제로가 됨)
		,       입보총액			=   ROUND(SUM(RD.입보총액), -6)
								--2016.07.20
                                -   CASE WHEN ROUND(ABS(SUM(RD.근저당과부족)), -6) > SUM(RD.근저당권)
									THEN SUM(RD.근저당권)
									ELSE ROUND(ABS(SUM(RD.근저당과부족)), -6)
									END
        ,       입보율				=   CASE WHEN SUM(RD.확정액3분의1) = 0
										THEN    1
										ELSE    SUM(RD.입보총액) / SUM(RD.확정액3분의1)
										END
        ,       과부족3분의1		=   ROUND(SUM(RD.입보총액) - SUM(RD.확정액3분의1), -6)

        ,       전월수수료			=   SUM(RD.전월수수료)
        ,       전전월수수료		=   SUM(RD.전전월수수료)
        ,       전전전월수수료      =   SUM(RD.전전전월수수료)
        ,       직3평균수수료       =   SUM(RD.직3평균수수료)
        ,       당월예상수수료      =   0

        ,       최고수수료년월      =   MAX(RD.최고수수료년월)
        ,       최고수수료금액      =   SUM(RD.최고수수료금액)

        ,       근저당권			=   SUM(RD.근저당권)
        ,       근저당과부족		=   SUM(RD.근저당과부족)
        ,       질권설정			=   SUM(RD.질권설정)
        ,       현금예치			=   SUM(RD.현금예치)
        ,       회사주식			=   SUM(RD.회사주식)
		,		미지급총액			=	SUM(RD.미지급총액)

        ,       위험충당금			=   SUM(RD.위험충당금)
        ,       위험충당금환급		=   SUM(RD.위험충당금환급)
        ,       위험충당금잔액		=   SUM(RD.위험충당금잔액)
        ,       직3평균수수료20p	=   SUM(RD.직3평균수수료20p)

        ,       협회등록지점담보합계	=   SUM(RD.협회등록지점담보합계)
        ,       협회미등록지점담보합계	=   SUM(RD.협회미등록지점담보합계)

        FROM    (
                SELECT  점포코드			= AA.점포코드
                ,       본점여부			= MAX(AA.본점여부)
                ,       점포구분			= MAX(AA.점포구분)
                ,       점포장				= MAX(AA.협회등록지점장명)
                ,       지사장확약서		= MAX(AA.입보확약서)
                ,       설립승인일			= MAX(AA.설립승인일)
                ,       영업월				= MAX(AA.영업월)

                --직전3개월 합산수수료의 1/3(자동차 제외), 산출액이 부치(-)일 경우 0원
                ,       확정액3분의1      =   --본점여부
                                            CASE WHEN MAX(AA.본점여부) = 'T'
                                            THEN    --본점
                                                    CASE WHEN MAX(AA.점포구분) IN ('J01','J02')
                                                    --THEN    SUM(AA.직3평균수수료)
                                                    THEN
                                                            --2016.04.28 전산개발요청 2484 박종규
                                                            --  4개지사는 원래 일반지사였는데
                                                            --  성과팀에서 편입지사로 분류를 하는 바람에
                                                            --  점포입보 확정액 산출이 잘못되고 있으니
                                                            --  산출식을 일반지사로 바꿔달라는 요청
                                                            --  강북본부 리치앤머니지사 (A111001 - 박정호)
                                                            --  부산본부 동래지사 (A414001 - 진민경)
                                                            --  대구본부 미래지사 (A506001 - 김정진)
                                                            --  중부본부 대전지사 (A809001 - 김동겸)
                                                            --2016.06.03 전산개발요청 2522 박종규 | 전산개발요청 2484 추가건
                                                            --  강북본부 미리내지사 (A110001 - 박석준)
                                                            CASE WHEN MAX(AA.점포코드) IN    ( '0000000236'		-- select * from 점포마스터 where 과거조직코드 = 'A111001'
																							 , '0000000476'		-- select * from 점포마스터 where 과거조직코드 = 'A414001'
                                                                                             , '0000000661'		-- select * from 점포마스터 where 과거조직코드 = 'A506001'
                                                                                             , '0000000834'		-- select * from 점포마스터 where 과거조직코드 = 'A809001'
                                                                                             , '0000000240'		-- select * from 점포마스터 where 과거조직코드 = 'A110001'
                                                                                             )
                                                            THEN    CASE WHEN SUM(AA.직3평균수수료) < 50000000
                                                                    THEN 50000000
                                                                    ELSE SUM(AA.직3평균수수료)
                                                                    END
                                                            ELSE    SUM(AA.직3평균수수료)
                                                            END
                                                    ELSE    --창립, 편입지사 외
                                                            CASE WHEN SUM(AA.직3평균수수료) < 50000000
                                                            THEN 50000000
                                                            ELSE SUM(AA.직3평균수수료)
                                                            END
                                                    END
                                            ELSE    --지점
                                                    CASE WHEN SUM(AA.직3평균수수료) < 30000000
                                                    THEN 30000000
                                                    ELSE SUM(AA.직3평균수수료)
                                                    END
                                            END
                ,       산출액3분의1       =   CASE WHEN SUM(AA.직3평균수수료) <= 0
                                            THEN    0
                                            ELSE    SUM(AA.직3평균수수료)
                                            END
                ,       입보총액        =   SUM(AA.근저당권)
                                        +   SUM(AA.질권설정)
                                        +   SUM(AA.현금예치)
                                        +   SUM(AA.회사주식)
										+	SUM(AA.미지급총액)
                                        +   SUM(AA.위험충당금잔액)
                                        +   CASE WHEN SUM(AA.직3평균수수료) <= 0
                                            THEN    0
                                            ELSE    FLOOR(SUM(AA.직3평균수수료) * 0.2)
                                            END

                ,       입보금합계			=   SUM(AA.입보금합계)
                ,       전월수수료			=   SUM(AA.전월수수료)
                ,       전전월수수료        =   SUM(AA.전전월수수료)
                ,       전전전월수수료      =   SUM(AA.전전전월수수료)
                ,       직3평균수수료       =   SUM(AA.직3평균수수료)

                ,       최고수수료년월		=   ''
                ,       최고수수료금액      =   0

                ,       근저당권			=   SUM(AA.근저당권)
                ,       근저당과부족		=   SUM(AA.근저당과부족)
                ,       질권설정			=   SUM(AA.질권설정)
                ,       현금예치			=   SUM(AA.현금예치)
                ,       회사주식			=   SUM(AA.회사주식)
				,		미지급총액			=	SUM(AA.미지급총액)

                ,       위험충당금			=   SUM(AA.위험충당금)
                ,       위험충당금환급      =   SUM(AA.위험충당금환급)
                ,       위험충당금잔액		=   SUM(AA.위험충당금잔액)

                ,       직3평균수수료20p	=   FLOOR(SUM(AA.직3평균수수료) * 0.2)

                ,       협회등록지점담보합계	=   SUM(AA.협회등록지점담보합계)
                ,       협회미등록지점담보합계	=   SUM(AA.협회미등록지점담보합계)

                FROM    (
                        SELECT  B1.점포코드
                        ,       B1.점포구분
                        ,       B1.본점여부
                        ,       B1.협회등록지점장명
                        ,       B1.입보확약서
                        ,       B1.설립승인일
                        ,       B1.영업월

                        ,       ISNULL(P1.전월수수료, 0)				AS 전월수수료
                        ,       ISNULL(P2.전전월수수료, 0)				AS 전전월수수료
                        ,       ISNULL(P3.전전전월수수료, 0)			AS 전전전월수수료
                        ,       ISNULL(P1.전월수수료, 0)
                            +   ISNULL(P2.전전월수수료, 0)
                            +   ISNULL(P3.전전전월수수료, 0)			AS 입보금합계
                        ,       FLOOR(
                                (
                                ISNULL(P1.전월수수료, 0)
                            +   ISNULL(P2.전전월수수료, 0)
                            +   ISNULL(P3.전전전월수수료, 0)
                                ) / 3)									AS 직3평균수수료

                        ,       ISNULL(G1.QRT_AMOUNT_G3, 0)				AS 근저당권
                        ,       ISNULL(G3.MV_M02_F02, 0)				AS 근저당과부족
                        ,       ISNULL(G1.QRT_AMOUNT_G6, 0)
                            +   ISNULL(G1.QRT_AMOUNT_G7, 0)
                            +   ISNULL(G1.QRT_AMOUNT_G8, 0)
                            +   ISNULL(G1.QRT_AMOUNT_G9, 0)				AS 질권설정
                        ,       ISNULL(G1.QRT_AMOUNT_G4, 0)				AS 현금예치
                        ,       ISNULL(G1.QRT_AMOUNT_G10, 0)			AS 회사주식
						,       ISNULL(G4.미지급총액, 0)				AS 미지급총액

                        ,       ISNULL(R1.담보액, 0)					AS 위험충당금
                        ,       ISNULL(R2.담보액, 0)					AS 위험충당금환급
                        ,       ISNULL(R1.담보액, 0)
                            -   ISNULL(R2.담보액, 0)					AS 위험충당금잔액

                        ,       ISNULL(G1.QRT_AMOUNT_G8, 0)				AS 협회등록지점담보합계
                        ,       ISNULL(G2.QRT_AMOUNT_G8, 0)				AS 협회미등록지점담보합계
                        FROM    (
                                --협회 등록된 지점만
                                SELECT  AC.점포코드
                                ,       AC.직상점포코드
                                ,       AC.점포구분
                                ,       AC.직할여부        AS 본점여부
                                ,       AC.협회등록지점장명
                                ,       AC.입보확약서		--select * from IS_ACCCOMPANY
                                ,       AC.설립승인일
                                ,       영업월   =   CASE WHEN ISDATE(AC.설립승인일) = 1
                                                        THEN DATEDIFF(MONTH , CONVERT(DATETIME, SUBSTRING(AC.설립승인일, 1, 4) + '-' + SUBSTRING(AC.설립승인일, 5, 2) + '-' + SUBSTRING(AC.설립승인일, 7, 2), 120)
                                                                            , CONVERT(DATETIME, SUBSTRING(@업적년월, 1, 4) + '-' + SUBSTRING(@업적년월, 5, 2) + '-01', 120)		--@업적년월
                                                                            ) + 1
                                                        ELSE 0
                                                        END

                                FROM    점포마스터						AC  WITH(NOLOCK)
                                        --LEFT OUTER JOIN 점포마스터      BR  WITH(NOLOCK)    ON  AC.점포코드 = BR.점포코드
                                        LEFT OUTER JOIN 점포마스터      DV  WITH(NOLOCK)    ON  AC.직상점포코드 = DV.점포코드

                                WHERE   1=1
								AND		AC.사용여부 = 'T'		--YN_USE
                                AND     AC.점포영업유무 = 'T'
                                AND     AC.직상점포코드 NOT IN ('0000000001','0000000010','0000000271','0000000920','0000000916','0000000915','0000000896','0000000897')		--'AAAA','AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE'
                                AND     ISDATE(AC.협회신고일) = 1
                                AND     ISNULL(AC.협회폐쇄일, '') = ''
								)   B1
                                LEFT OUTER JOIN (
                                                --당월수수료
                                                SELECT  B.점포코드                                                               AS 점포코드
                                                ,       CASE WHEN SUM(A.PAYTOTAL) < 0 THEN ABS(SUM(A.PAYTOTAL)) ELSE 0 END       AS 입보금합계
                                                FROM    (
                                                        SELECT  CASE WHEN ISDATE(B.협회신고일) = 1 AND ISNULL(B.협회폐쇄일, '') = '' THEN B.점포코드 ELSE B.직할점포코드 END        AS 점포코드
                                                        ,       A.PAYTOTAL																											AS PAYTOTAL
                                                        FROM    IS_INCOMETOTAL                  A	(NOLOCK)
                                                                LEFT OUTER JOIN 점포마스터		B   (NOLOCK) ON  A.CD_COMPANY = B.점포코드
                                                        WHERE   A.ACCYYMM = @업적년월
                                                        --AND     A.CD_COMPANY NOT IN ('AAAA','AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE')
                                                        AND     A.ISRCORPCD <> 'CAR'
                                                        )                               A
                                                        LEFT OUTER JOIN 점포마스터		B   WITH(NOLOCK)    ON  A.점포코드 = B.점포코드
                                                        --LEFT OUTER JOIN 점포마스터      C   WITH(NOLOCK)    ON  B.점포코드 = C.점포코드           --지점
                                                GROUP BY B.점포코드
                                                ) P0
                                    ON  B1.점포코드 = P0.점포코드
                                LEFT OUTER JOIN (
                                                --전월수수료 전월수수료
                                                SELECT  B.점포코드			AS 점포코드
                                                ,       SUM(A.PAYTOTAL)		AS 전월수수료
                                                FROM    (
                                                        SELECT  CASE WHEN ISDATE(B.협회신고일) = 1 AND ISNULL(B.협회폐쇄일, '') = '' THEN B.점포코드 ELSE B.직할점포코드 END    AS 점포코드
                                                        ,       A.PAYTOTAL																										AS PAYTOTAL
                                                        FROM    IS_INCOMETOTAL                  A	(NOLOCK)
                                                                LEFT OUTER JOIN 점포마스터		B   (NOLOCK) ON  A.CD_COMPANY = B.점포코드
                                                        WHERE   A.ACCYYMM = @P1_MON
                                                        --AND     A.CD_COMPANY NOT IN ('AAAA','AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE')
                                                        AND     A.ISRCORPCD <> 'CAR'
                                                        )									A
                                                        LEFT OUTER JOIN 점포마스터			B   WITH(NOLOCK)    ON  A.점포코드 = B.점포코드
                                                        --LEFT OUTER JOIN 점포마스터          C   WITH(NOLOCK)    ON  B.점포코드 = C.점포코드           --지점
                                                GROUP BY B.점포코드
                                                ) P1
                                    ON  B1.점포코드 = P1.점포코드
                                LEFT OUTER JOIN (
                                                --전전월수수료 전전월수수료
                                                SELECT  B.점포코드           AS 점포코드
                                                ,       SUM(A.PAYTOTAL)     AS 전전월수수료
                                                FROM    (
                                                        SELECT  CASE WHEN ISDATE(B.협회신고일) = 1 AND ISNULL(B.협회폐쇄일, '') = '' THEN B.점포코드 ELSE B.직할점포코드 END       AS 점포코드
                                                        ,       A.PAYTOTAL                                                                                                  AS PAYTOTAL
                                                        FROM    IS_INCOMETOTAL                  A	(NOLOCK)
                                                                LEFT OUTER JOIN 점포마스터		B	(NOLOCK) ON  A.CD_COMPANY = B.점포코드
                                                        WHERE   A.ACCYYMM = @P2_MON
                                                        --AND     A.CD_COMPANY NOT IN ('AAAA','AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE')
                                                        AND     A.ISRCORPCD <> 'CAR'
                                                        )                               A
                                                        LEFT OUTER JOIN 점포마스터		B   WITH(NOLOCK)    ON  A.점포코드 = B.점포코드
                                                        --LEFT OUTER JOIN 점포마스터      C   WITH(NOLOCK)    ON  B.점포코드 = C.점포코드           --지점
                                                GROUP BY B.점포코드
                                                ) P2
                                    ON  B1.점포코드 = P2.점포코드
                                LEFT OUTER JOIN (
                                                --전전전월수수료 전전전월수수료
                                                SELECT  B.점포코드           AS 점포코드
                                                ,       SUM(A.PAYTOTAL)     AS 전전전월수수료
                                                FROM    (
                                                        SELECT  CASE WHEN ISDATE(B.협회신고일) = 1 AND ISNULL(B.협회폐쇄일, '') = '' THEN B.점포코드 ELSE B.직할점포코드 END       AS 점포코드
                                                        ,       A.PAYTOTAL                                                                                                  AS PAYTOTAL
                                                        FROM    IS_INCOMETOTAL                  A	(NOLOCK)		--select * from IS_INCOMETOTAL
                                                                LEFT OUTER JOIN 점포마스터		B   (NOLOCK) ON  A.CD_COMPANY = B.점포코드
                                                        WHERE   A.ACCYYMM = @P3_MON
                                                        --AND     A.CD_COMPANY NOT IN ('AAAA','AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE')
                                                        AND     A.ISRCORPCD <> 'CAR'
                                                        )                               A
                                                        LEFT OUTER JOIN 점포마스터		B   WITH(NOLOCK)    ON  A.점포코드 = B.점포코드
                                                        --LEFT OUTER JOIN 점포마스터      C   WITH(NOLOCK)    ON  B.점포코드 = C.점포코드           --지점
                                                GROUP BY B.점포코드
                                                ) P3
                                    ON  B1.점포코드 = P3.점포코드
                                LEFT OUTER JOIN (
                                                --협회 등록지점 위험충당금(자본적립 + 위험충당 + 도입충당)
                                                SELECT  B.점포코드					AS 점포코드
                                                ,       SUM(A.담보액)				AS 담보액
                                                FROM    (
                                                        SELECT  CASE WHEN ISDATE(B.협회신고일) = 1 AND ISNULL(B.협회폐쇄일, '') = '' THEN B.점포코드 ELSE B.직할점포코드 END       AS 점포코드
                                                        ,       ISNULL(A.자본적립금액, 0)
                                                            +   ISNULL(A.위험충당금액, 0)
                                                            +   ISNULL(A.위험충당금액2, 0)                                                                                 AS 담보액
                                                        FROM    수수료지사별출금				A	(NOLOCK)		-- select * from IS_BRANCHPAYINGOUT
                                                                LEFT OUTER JOIN 점포마스터		B   (NOLOCK) ON  A.점포코드 = B.점포코드
                                                        --2015.12.17 전체금액
                                                        --WHERE   A.CD_COMPANY NOT IN ('AAAA','AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE')
														--WHERE 	B.점포코드 <> ''
														--2016.10.17
														WHERE   A.업적년월 <= @업적년월	
                                                        )                               A
                                                        LEFT OUTER JOIN 점포마스터		B   WITH(NOLOCK)    ON  A.점포코드 = B.점포코드
                                                        --LEFT OUTER JOIN 점포마스터		C   WITH(NOLOCK)    ON  B.점포코드 = C.점포코드           --지점
                                                GROUP BY B.점포코드
                                                ) R1
                                    ON  B1.점포코드 = R1.점포코드
                                LEFT OUTER JOIN (
                                                --적립금 및 위험충당금 누적합계
                                                --SELECT  B.점포코드                   AS 점포코드
                                                --,       SUM(A.담보액)				AS 담보액
                                                --FROM    (
                                                --        SELECT  CASE WHEN ISDATE(B.협회신고일) = 1 AND ISNULL(B.협회폐쇄일, '') = '' THEN B.점포코드 ELSE B.직할점포코드 END       AS 점포코드
                                                --        ,       ISNULL(A.EXPENSEAMOUNT, 0)
                                                --            +   ISNULL(A.RESERVEAMOUNT, 0)
                                                --            +   ISNULL(A.RESERVEAMOUNT1, 0)                                                                                 AS 담보액
                                                --        FROM    IS_BRANCHPAYINGOUT              A
                                                --                LEFT OUTER JOIN 점포마스터		B   ON  A.CD_COMPANY = B.점포코드
                                                --        WHERE   A.ACCYYMM <= @P38_MON
                                                --        --AND     A.CD_COMPANY NOT IN ('AAAA','AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE')
												--		AND		B.점포코드 <> ''
                                                --        )                               A
                                                --        LEFT OUTER JOIN 점포마스터		B   WITH(NOLOCK)    ON  A.점포코드 = B.점포코드
                                                --        --LEFT OUTER JOIN 점포마스터      C   WITH(NOLOCK)    ON  B.점포코드 = C.점포코드           --지점
                                                --GROUP BY B.점포코드
												--2016.10.17		FI_RISKALLOWANCES_RETURN_VER2
												--적립금 및 위험충당금 누적합계
                                                SELECT  B.점포코드						AS 점포코드
                                                ,       SUM(A.담보액)					AS 담보액
                                                FROM    (
                                                        SELECT  CASE WHEN ISDATE(B.협회신고일) = 1 AND ISNULL(B.협회폐쇄일, '') = '' THEN B.점포코드 ELSE B.직할점포코드 END		AS 점포코드
                                                        ,       ISNULL(A.반환액, 0)																									AS 담보액
                                                        
														FROM    위험충당금반환				A	(NOLOCK)
                                                                LEFT OUTER JOIN 점포마스터  B   (NOLOCK) ON  A.점포코드 = B.점포코드
                                                        WHERE   A.지급년월 <= @업적년월
                                                        --AND     A.CD_COMPANY NOT IN ('AAAA','AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE')
                                                        )                               A
                                                        LEFT OUTER JOIN 점포마스터		B   WITH(NOLOCK)    ON  A.점포코드 = B.점포코드

                                                GROUP BY B.점포코드
                                                ) R2
                                    ON  B1.점포코드 = R2.점포코드

                                LEFT OUTER JOIN (
                                                --협회 등록지점
                                                SELECT  B.점포코드                                                          AS 점포코드
                                                ,       SUM(CASE WHEN A.유효담보코드 = 'S01'    THEN A.담보액 ELSE 0 END)   AS QRT_AMOUNT_G1    --보증보험
                                                ,       SUM(CASE WHEN A.유효담보코드 = 'S02'    THEN A.담보액 ELSE 0 END)   AS QRT_AMOUNT_G2    --연대보증
                                                ,       SUM(CASE WHEN A.유효담보코드 = 'S03'    THEN A.담보액 ELSE 0 END)   AS QRT_AMOUNT_G3    --근저당
                                                ,       SUM(CASE WHEN A.유효담보코드 = 'S04'    THEN A.담보액 ELSE 0 END)   AS QRT_AMOUNT_G4    --예치금
                                                ,       SUM(CASE WHEN A.유효담보코드 = 'S05'    THEN A.담보액 ELSE 0 END)   AS QRT_AMOUNT_G5    --약속어음(공증)
                                                ,       SUM(CASE WHEN A.유효담보코드 = 'S06'    THEN A.담보액 ELSE 0 END)   AS QRT_AMOUNT_G6    --보험
                                                ,       SUM(CASE WHEN A.유효담보코드 = 'S07'    THEN A.담보액 ELSE 0 END)   AS QRT_AMOUNT_G7    --은행예적금
                                                ,       SUM(CASE WHEN A.유효담보코드 = 'S08'    THEN A.담보액 ELSE 0 END)   AS QRT_AMOUNT_G8    --증권
                                                ,       SUM(CASE WHEN A.유효담보코드 = 'S09'    THEN A.담보액 ELSE 0 END)   AS QRT_AMOUNT_G9    --채권
                                                ,       SUM(CASE WHEN A.유효담보코드 = 'S10'    THEN A.담보액 ELSE 0 END)   AS QRT_AMOUNT_G10   --회사주식

                                                FROM    BR_EFFECTIVE_GUARANTEE          A	(NOLOCK)		-- select * from BR_EFFECTIVE_GUARANTEE
                                                        LEFT OUTER JOIN 점포마스터      B   WITH(NOLOCK)    ON  A.점포코드 = B.점포코드   --지점
                                                        --LEFT OUTER JOIN 점포마스터		C   WITH(NOLOCK)    ON  B.직상점포코드 = C.점포코드
                                                WHERE   1=1
                                                --AND     A.담보종료여부 = 'F'
                                                --2016.06.22
												AND     A.담보종료여부 IN ('F','B')				--유효,시가미달
                                                --2015.07.16
                                                --AND     A.QRT_PURPOSE = 'Q01'   --계약입보
                                                --AND     A.담보목적 IN ('Q01','Q07')   --2016.05.12 계약입보,관심계약입보
												--2016.07.05
												AND     A.담보목적 IN ('Q01','Q07','Q08')
                                                AND     ISDATE(B.협회신고일) = 1
                                                AND     ISNULL(B.협회폐쇄일, '') = ''
                                                GROUP BY B.점포코드
                                                ) G1
                                    ON  B1.점포코드 = G1.점포코드
                                LEFT OUTER JOIN (
                                                --협회 미등록지점
                                                SELECT  B.직할점포코드                                                      AS 점포코드
                                                ,       SUM(CASE WHEN A.유효담보코드 = 'S01'    THEN A.담보액 ELSE 0 END)   AS QRT_AMOUNT_G1    --보증보험
                                                ,       SUM(CASE WHEN A.유효담보코드 = 'S02'    THEN A.담보액 ELSE 0 END)   AS QRT_AMOUNT_G2    --연대보증
                                                ,       SUM(CASE WHEN A.유효담보코드 = 'S03'    THEN A.담보액 ELSE 0 END)   AS QRT_AMOUNT_G3    --근저당
                                                ,       SUM(CASE WHEN A.유효담보코드 = 'S04'    THEN A.담보액 ELSE 0 END)   AS QRT_AMOUNT_G4    --예치금
                                                ,       SUM(CASE WHEN A.유효담보코드 = 'S05'    THEN A.담보액 ELSE 0 END)   AS QRT_AMOUNT_G5    --약속어음(공증)
                                                ,       SUM(CASE WHEN A.유효담보코드 = 'S06'    THEN A.담보액 ELSE 0 END)   AS QRT_AMOUNT_G6    --보험
                                                ,       SUM(CASE WHEN A.유효담보코드 = 'S07'    THEN A.담보액 ELSE 0 END)   AS QRT_AMOUNT_G7    --은행예적금
                                                ,       SUM(CASE WHEN A.유효담보코드 = 'S08'    THEN A.담보액 ELSE 0 END)   AS QRT_AMOUNT_G8    --증권
                                                ,       SUM(CASE WHEN A.유효담보코드 = 'S09'    THEN A.담보액 ELSE 0 END)   AS QRT_AMOUNT_G9    --채권
                                                ,       SUM(CASE WHEN A.유효담보코드 = 'S10'    THEN A.담보액 ELSE 0 END)   AS QRT_AMOUNT_G10   --회사주식

                                                FROM    BR_EFFECTIVE_GUARANTEE          A	(NOLOCK)
                                                        LEFT OUTER JOIN 점포마스터      B   WITH(NOLOCK)    ON  A.점포코드 = B.점포코드  --지점
                                                        --LEFT OUTER JOIN 점포마스터		C   WITH(NOLOCK)    ON  B.직할점포코드 = C.점포코드  --select * from 점포마스터 where ISDATE(협회신고일) <> 1
                                                WHERE   1=1
                                                --AND     A.담보종료여부 = 'F'
												--2016.06.22
												--AND     A.담보종료여부 IN ('F','B')				--유효,시가미달
                                                --2016.11.07
												AND     A.담보종료여부 IN ('F','B','C')			--유효,시가미달,경매진행

                                                --2015.07.16
                                                --AND     A.QRT_PURPOSE = 'Q01'   --계약입보
                                                --AND     A.담보목적 IN ('Q01','Q07')   --2016.05.12 계약입보,관심계약입보
												--2016.07.05
												AND     A.담보목적 IN ('Q01','Q07','Q08')
                                                AND     ISDATE(B.협회신고일) <> 1
                                                GROUP BY B.직할점포코드
                                                ) G2
                                    ON  B1.점포코드 = G2.점포코드
                                --2016.05.16 근저당과부족
								--2016.08.08 근저당과부족
                                LEFT OUTER JOIN (
                                                SELECT  B.점포코드
                                                ,       SUM(CASE WHEN A.MV_M02_F01 < ABS(A.MV_M02_F02)
															THEN -A.MV_M02_F01
															ELSE A.MV_M02_F02
															END)										AS MV_M02_F02		--2016.08.08
                                                FROM    (
                                                        SELECT  점포코드
                                                        --개월당
														,		MV_M02_F01  = A.담보액
                                                        ,       MV_M02_F02  =   (
                                                                                    CASE WHEN   (
                                                                                                (
                                                                                                    CASE WHEN A.유효담보코드 = 'S03' AND ISNULL( A.매매년월, '' ) != '' THEN
                                                                                                    CAST(
                                                                                                        (   A.매매금액 +
                                                                                                        (   A.매매금액 *
                                                                                                        (   ( 0.05 / 12 ) *
                                                                                                            ( DATEDIFF( MONTH, CONVERT( NVARCHAR(8), DATEADD( MONTH, 0, A.매매년월 + '01'), 112), CONVERT( NVARCHAR(8), GETDATE(), 112 ) ) )
                                                                                                        ))) AS NUMERIC(18,0)
                                                                                                        )
                                                                                                    ELSE    0
                                                                                                    END
                                                                                                )
                                                                                                >
                                                                                                (
                                                                                                    CASE WHEN A.유효담보코드 = 'S03' AND ISNULL(A.거래년월,'') != '' THEN CAST(   ( A.거래금액 / 0.7 ) AS NUMERIC(18,0) )
                                                                                                    ELSE    0
                                                                                                    END
                                                                                                )
                                                                                                )
                                                                                        THEN    (
                                                                                                    CASE WHEN A.유효담보코드 = 'S03' AND ISNULL( A.매매년월, '' ) != '' THEN
                                                                                                    CAST(
                                                                                                        (   A.매매금액 +
                                                                                                        (   A.매매금액 *
                                                                                                        (   ( 0.05 / 12 ) *
                                                                                                            ( DATEDIFF( MONTH, CONVERT( NVARCHAR(8), DATEADD( MONTH, 0, A.매매년월 + '01'), 112), CONVERT( NVARCHAR(8), GETDATE(), 112 ) ) )
                                                                                                        ))) AS NUMERIC(18,0)
                                                                                                        )
                                                                                                    ELSE    0
                                                                                                    END
                                                                                                )
                                                                                        ELSE    (
                                                                                                CASE WHEN A.유효담보코드 = 'S03' AND ISNULL(A.거래년월,'') != '' THEN CAST(   ( A.거래금액 / 0.7 ) AS NUMERIC(18,0) )
                                                                                                ELSE    0
                                                                                                END
                                                                                                )
                                                                                    END
                                                                                    -
                                                                                    (
                                                                                        CASE WHEN A.유효담보코드 = 'S03' THEN  A.선순위설정금액
                                                                                        ELSE 0
                                                                                        END
                                                                                    )
                                                                                    )
                                                                                    -
                                                                                    (
                                                                                        CASE WHEN A.유효담보코드 = 'S03' THEN  A.담보액
                                                                                        ELSE 0
                                                                                        END
                                                                                    )

                                                        FROM    BR_EFFECTIVE_GUARANTEE			A	(NOLOCK)		-- select * from BR_EFFECTIVE_GUARANTEE
                                                                

                                                        WHERE   A.유효담보코드 = 'S03'
                                                        --AND     A.담보종료여부 = 'F'
                                                        --2016.06.22
														--AND     A.담보종료여부 IN ('F','B')				--유효,시가미달
														--2016.11.07
														AND     A.담보종료여부 IN ('F','B','C')				--유효,시가미달
                                                        --AND     A.담보목적 IN ('Q01','Q06','Q07')   --2016.05.16 계약입보,이관담보,관심계약입보
														--2016.07.05
														AND     A.담보목적 IN ('Q01','Q06','Q07','Q08')
                                                        
                                                        )   A
														LEFT OUTER JOIN 점포마스터      B   WITH(NOLOCK)    ON  A.점포코드 = B.점포코드   --지점
														WHERE   A.MV_M02_F02 < 0
														GROUP BY B.점포코드
                                                ) G3
                                    ON  B1.점포코드 = G3.점포코드
								LEFT OUTER JOIN (
                                                --수수료분급
                                                SELECT  CD_BRANCH			AS 점포코드
                                                ,       SUM(HOLD_AMOUNT)	AS 미지급총액    --미지급 총액

                                                FROM    BR_DIVIEDPAY_HISTORY	(NOLOCK)
                                                --WHERE   PAY_YYMM = @PAY_MON
                                                WHERE   PAY_YYMM = @업적년월		--기준년월이 8월인 경우 7월 지급분
												AND		ISNULL(EXP_YYMM, '') = ''
                                                GROUP BY CD_BRANCH
                                                ) G4
                                    ON  B1.점포코드 = G4.점포코드
                        ) AA
                GROUP BY AA.점포코드
                --2015.12.15
                UNION ALL
                --직전2년중 최고수수료
                SELECT  점포코드				= AA.점포코드
                ,       본점여부			= ''
                ,       점포구분			= ''
                ,       점포장				= ''
                ,       지사장확약서		= ''
                ,       설립승인일			= ''
                ,       영업월				= ''

                ,       확정액3분의1		= 0
                ,       산출액3분의1		= 0
                ,       입보총액			= 0

                ,       입보금합계			= 0
                ,       전월수수료			= 0
                ,       전전월수수료		= 0
                ,       전전전월수수료		= 0
                ,       직3평균수수료		= 0

                ,       최고수수료년월		= MAX(BB.MAX_YYMM)
                ,       최고수수료금액		= SUM(AA.MAX_SUM)

                ,       근저당권			= 0
                ,       근저당과부족		= 0
                ,       질권설정			= 0
                ,       현금예치			= 0
                ,       회사주식			= 0
				,		미지급총액			= 0

                ,       위험충당금			= 0
                ,       위험충당금환급		= 0
                ,       위험충당금잔액		= 0

                ,       직3평균수수료20p	= 0

                ,       협회등록지점담보합계	= 0
                ,       협회미등록지점담보합계	= 0

                FROM    (
                        SELECT  A.점포코드           AS 점포코드
                        ,       MAX(A.입보금합계)    AS MAX_SUM
                        FROM    (
                                SELECT  A.ACCYYMM			AS 업적년월
                                ,       B.점포코드          AS 점포코드
                                ,       SUM(A.PAYTOTAL)     AS 입보금합계
                                FROM    (
                                        SELECT  A.ACCYYMM
                                        ,       CASE WHEN ISDATE(B.협회신고일) = 1 AND ISNULL(B.협회폐쇄일, '') = '' THEN B.점포코드 ELSE B.직할점포코드 END		AS 점포코드
                                        ,       A.PAYTOTAL																											AS PAYTOTAL
                                        FROM    IS_INCOMETOTAL                  A	(NOLOCK)	--select * from IS_INCOMETOTAL	select * from 점포마스터
                                                LEFT OUTER JOIN 점포마스터		B   (NOLOCK) ON  A.CD_COMPANY = B.점포코드
                                        WHERE   A.ACCYYMM BETWEEN @P24_MON AND @P1_MON
                                        AND     A.CD_COMPANY NOT IN ('0000000001','0000000010','0000000271','0000000920','0000000916','0000000915','0000000896','0000000897')		--'AAAA','AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE'
                                        AND     A.ISRCORPCD <> 'CAR'
                                        )                               A
                                        LEFT OUTER JOIN 점포마스터	    B   WITH(NOLOCK)    ON  A.점포코드 = B.점포코드
                                        --LEFT OUTER JOIN 점포마스터      C   WITH(NOLOCK)    ON  B.직상점포코드 = C.점포코드           --지점
                                GROUP BY A.ACCYYMM, B.점포코드
                                )   A
                        GROUP BY A.점포코드
                        )   AA
                        LEFT OUTER JOIN (
                                        SELECT  B.점포코드					AS 점포코드
                                        ,       SUM(A.PAYTOTAL)				AS PAYTOTAL
                                        ,       A.업적년월				AS MAX_YYMM
                                        FROM    (
                                                SELECT  A.ACCYYMM			AS 업적년월
                                                ,       CASE WHEN ISDATE(B.협회신고일) = 1 AND ISNULL(B.협회폐쇄일, '') = '' THEN B.점포코드 ELSE B.직할점포코드 END       AS 점포코드
                                                ,       A.PAYTOTAL			AS PAYTOTAL
                                                FROM    IS_INCOMETOTAL					A	(NOLOCK)
                                                        LEFT OUTER JOIN 점포마스터		B   (NOLOCK) ON  A.CD_COMPANY = B.점포코드
                                                WHERE   A.ACCYYMM BETWEEN @P24_MON AND @P1_MON --'201406' AND '201606' --
                                                AND     A.CD_COMPANY NOT IN ('0000000001','0000000010','0000000271','0000000920','0000000916','0000000915','0000000896','0000000897')		--'AAAA','AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE'
                                                AND     A.ISRCORPCD <> 'CAR'
                                                )                               A
                                                LEFT OUTER JOIN 점포마스터		B   WITH(NOLOCK)    ON  A.점포코드 = B.점포코드		--select * from IS_ACCCOMPANY
                                                --LEFT OUTER JOIN 점포마스터      C   WITH(NOLOCK)    ON  B.직상점포코드 = C.점포코드           --지점
                                        GROUP BY B.점포코드, A.업적년월
                                        )   BB
                            ON  AA.점포코드 = BB.점포코드 AND AA.MAX_SUM = BB.PAYTOTAL
                        INNER JOIN  (
                                    --협회 등록된 지점만
                                    SELECT  AC.점포코드
                                    --,       AC.CD_COMPANY
                                    --,       AC.점포구분
                                    --,       AC.YN_BS        AS 본점여부
                                    --,       AC.점포장
                                    --,       AC.지사장확약서
                                    --,       AC.설립승인일
                                    --,       영업월   =   CASE WHEN ISDATE(AC.설립승인일) = 1
                                    --                      THEN DATEDIFF(MONTH , CONVERT(DATETIME, SUBSTRING(AC.설립승인일, 1, 4) + '-' + SUBSTRING(AC.설립승인일, 5, 2) + '-' + SUBSTRING(AC.설립승인일, 7, 2), 120)
                                    --                                          , CONVERT(DATETIME, SUBSTRING(@업적년월, 1, 4) + '-' + SUBSTRING(@업적년월, 5, 2) + '-01', 120)
                                    --                                          ) + 1
                                    --                      ELSE 0
                                    --                      END

                                    FROM    점포마스터               AC	(NOLOCK)
                                            --LEFT OUTER JOIN OG_DEPT     BR  WITH(NOLOCK)  ON  AC.CD_DEPT = BR.CD_DEPT
                                            --LEFT OUTER JOIN OG_DEPT     DV  WITH(NOLOCK)  ON  BR.지사코드 = DV.CD_DEPT

                                    WHERE   AC.사용여부 = 'T'			--YN_USE
                                    AND     AC.점포영업유무 = 'T'		--YN_LEASEDISPLAY
                                    AND     AC.점포코드 NOT IN ('0000000001','0000000010','0000000271','0000000920','0000000916','0000000915','0000000896','0000000897')		--'AAAA','AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE'
                                    AND     ISDATE(AC.협회신고일) = 1
                                    AND     ISNULL(AC.협회폐쇄일, '') = ''
                                    )   CC
                            ON  AA.점포코드 = CC.점포코드

                WHERE   1=1		--(len(@지점코드)=0 OR AA.점포코드 = @지점코드)
				
                GROUP BY AA.점포코드
                )                           RD
                --LEFT OUTER JOIN 점포마스터     BR  WITH(NOLOCK)    ON  RD.점포코드 = BR.점포코드
                --LEFT OUTER JOIN 점포마스터     DV  WITH(NOLOCK)    ON  BR.직상점포코드 = DV.점포코드
                --LEFT OUTER JOIN 점포마스터     RG  WITH(NOLOCK)    ON  DV.직상점포코드 = RG.점포코드
				INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월_이관용) BB ON RD.점포코드 = BB.점포코드

        WHERE   1=1
		
		--AND		(len(@본부코드)=0 OR RG.점포코드 = @본부코드)
		--
		--AND		(len(@지사코드)=0 OR DV.점포코드 = @지사코드)
		--
		--AND		(len(@지점코드)=0 OR BR.점포코드 = @지점코드)

        GROUP BY RD.점포코드
        ;
    END

END




