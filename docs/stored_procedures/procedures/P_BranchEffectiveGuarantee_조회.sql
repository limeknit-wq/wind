CREATE PROC [dbo].[P_BranchEffectiveGuarantee_조회]
/*========================================================*/
-- 작성일   :   2016.06.14
-- 작성자   :   
-- 설명     :   지사별 유효담보 - 조회
-- 변경이력 :
--
--              2015.12.18 박종규 추가요청
--              전산개발요청 2395 - 지점 검색조건에 따른 컬럼 및 프로세스 제조정
--              CS에서 저장시 CD_DIVISION 를 CD_BRANCH 로 변경했당
--
--              2016.03.08  박종규 요청
--              전산개발요청 2443 - 담보목적 검색조건 추가
--
--              2016.03.09  박종규 요청
--              전산개발요청 2444 - 폐점여부 컬럼 추가
--
--              2016.05.10  박종규 요청
--              전산개발요청 2486 - 산출식변경 ()
--              ※ 산출식 요약
--                  ①환산가(매매가,공시지가) - 입보담당자가 수작업 입력
--                  ②싯가 - 상기 매매가,공시지가중 큰 금액을 불러온다..
--                  ③나머지 항목은 위 2가지가 설정될 경우 자동계산 되게
--
--              2016.06.22  박종규 요청 (F:유효,B:시가미달,A:경매,T:만기)
--              전산개발요청 2527-2- 조회조건 변경
--                  유효 조회시 시가미달도 같이 조회되게 (경매,만기는 현행대로 각각 조회)
--
--				2016.08.29
--				공동채무자사실확인서 추가
--
-- EXEC P_BranchEffectiveGuarantee_조회 '0000000001','','',''
-- EXEC [dbo].[USP_BranchEffectiveGuarantee_Sel01_TMP] '','','',    '','F',''
-- exec USP_BranchEffectiveGuarantee_Sel01_TMP @CD_REGION=N'A100000',@CD_DIVISION=N'%',@CD_BRANCH=N'%',@CD_QUARANTEE=N''
/*========================================================*/
 @점포코드			AS	NVARCHAR(10)
 
--    @CD_REGION      AS  NVARCHAR(10)    --지역
--,   @CD_DIVISION    AS  NVARCHAR(10)    --지사
--,   @CD_BRANCH      AS  NVARCHAR(10)    --지점

, @유효담보코드		AS  NVARCHAR(10)    --CD_QUARANTEE 
, @담보종료여부		AS  NVARCHAR(1)     --YN_EXPIRE
, @담보목적			AS  NVARCHAR(3)		--QRT_PURPOSE
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

--		DECLARE @본부코드 NVARCHAR(10)	=	''
--		DECLARE @지사코드 NVARCHAR(10)	=	''
--		DECLARE @지점코드 NVARCHAR(10)	=	''
--		DECLARE @점포레벨 NVARCHAR(1)	=	''
--
--
--		SELECT @점포레벨 = 점포레벨 FROM 점포마스터 WHERE 점포코드 = @점포코드
--
--		IF @점포레벨 = '2'
--			BEGIN
--				SET @본부코드 = @점포코드
--				SET @지사코드 = ''
--				SET @지점코드 = ''
--			END
--		ELSE IF @점포레벨 = '4'
--			BEGIN
--				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
--				SET @지사코드 = @점포코드
--				SET @지점코드 = ''
--			END
--		ELSE IF @점포레벨 = '5'
--			BEGIN
--				SELECT @지사코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
--				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @지사코드
--				SET @지점코드 = @점포코드
--			END

    SELECT  EG.일련번호
    ,       BB.본부
    ,       BB.지점
    --2015.03.25 박찬호 부장
    --,     AC.NM_CHIEF
    ,       BB.협회등록지점장명     AS 협회등록지점장명
    ,       EG.직책
    --2015.09.16 박찬호 부장
    ,       EG.채무자
    --2015.12.11 박종규 차장
    ,       EG.매매년월
    ,       EG.매매금액
    ,       EG.거래년월
    ,       EG.거래금액

    ,       EG.유효담보코드
    ,       EG.담보내용
    ,       EG.담보액
    ,       EG.담보기간
    ,       EG.담보시작일
    ,       EG.담보종료일
    ,       EG.종료예고일
    ,       EG.담보종료여부
    ,       EG.담보물소유자
  --  ,       EG.담보유형
	,		EG.설정자
    ,       EG.담보순위
    ,       EG.선순위설정금액

    ,       EG.담보목적

    ,       CONVERT(NVARCHAR(8), EG.등록일자, 112)		AS 등록일자

    ,       ISNULL(BR.협회신고일, '')					AS 협회신고일
    ,       ISNULL(BR.협회폐쇄일, '')					AS 협회폐쇄일

	--개월당
    ,       CASE WHEN EG.유효담보코드 = 'S03' AND ISNULL( EG.매매년월, '' ) != '' THEN
            CAST(
					(   EG.매매금액 +
					(   EG.매매금액 * ( ( 0.05 / 12 ) *
					( DATEDIFF( MONTH, CONVERT( NVARCHAR(8), DATEADD( MONTH, 0, EG.매매년월 + '01'), 112), CONVERT( NVARCHAR(8), GETDATE(), 112 ) ) ) ) )
				) AS NUMERIC(18,0)
                                                                                                )
            ELSE    0
            END                                         AS 매매환산가

    ,       CASE WHEN EG.유효담보코드 = 'S03' AND ISNULL(EG.거래년월,'') != '' THEN CAST(   ( EG.거래금액 / 0.7 ) AS NUMERIC(18,0) )
            ELSE    0
            END                                         AS 거래환산가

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
            END															AS  담보가치_담보여력_싯가액
    ,           (
                    CASE WHEN EG.유효담보코드 = 'S03' THEN  EG.선순위설정금액
                    ELSE 0
                    END
                )                                                       AS  담보가치_담보여력_선순위액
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
            )                                                       AS  담보가치_담보여력_담보여력액
    ,       (
                CASE WHEN EG.유효담보코드 = 'S03' THEN  EG.담보액
                ELSE 0
                END
            )                                                       AS  담보가치_과부족_당사담보액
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
            )                                                       AS  담보가치_과부족_과부족액
	--2016.08.29
	,		EG.공동채무자사실확인서

	,		EG.등록사원코드
	-- 20170201 s
	,		EG.점포코드
	,       'Gulim,9,Bold' 폰트
	,		'black' 색상
	,		'0' 체크
	,       case when BR.사용여부 ='T' then '' else '#BAD8CA' end 백그라운드
    FROM    BR_EFFECTIVE_GUARANTEE				EG	(NOLOCK)
            --LEFT OUTER JOIN 점포마스터			BR  ON EG.점포코드   = BR.점포코드
            --LEFT OUTER JOIN 점포마스터			DV  ON BR.직상점포코드   = DV.점포코드
            --LEFT OUTER JOIN 점포마스터			RG  ON DV.직상점포코드   = RG.점포코드
			--※선택한 조직으로 조회
	        INNER JOIN F_ORG_TopDown(@점포코드)	BB	ON EG.점포코드	= BB.점포코드
			LEFT OUTER JOIN 점포마스터					BR  (NOLOCK)	ON BB.점포코드   = BR.점포코드

    WHERE   1=1

	AND		(len(@유효담보코드)=0 OR EG.유효담보코드 = @유효담보코드)

	--AND		(len(@담보종료여부)=0 OR EG.담보종료여부 = @담보종료여부)

	AND		(len(@담보목적)=0 OR EG.담보목적 = @담보목적)

	--2016.06.22  박종규 요청 (F:유효,B:시가미달,A:경매,T:만기)
    --전산개발요청 2527-2- 조회조건 변경
    --    유효 조회시 시가미달도 같이 조회되게 (경매,만기는 현행대로 각각 조회)
    --
    AND     (CASE WHEN @담보종료여부 = '' OR @담보종료여부 = '%' THEN '1' ELSE (CASE WHEN @담보종료여부 IN ('F','T') THEN '1' ELSE EG.담보종료여부 END) END)
        =   (CASE WHEN @담보종료여부 = '' OR @담보종료여부 = '%' THEN '1' ELSE (CASE WHEN @담보종료여부 IN ('F','T') THEN '1' ELSE @담보종료여부 END) END)
	--2016.11.07
	--유효선택시 시가미달, 경매진행 포함
    AND     (
				(CASE WHEN @담보종료여부 = 'F' THEN EG.담보종료여부	ELSE '1' END)
            =   (CASE WHEN @담보종료여부 = 'F' THEN 'F'				ELSE '1' END)
            OR
                (CASE WHEN @담보종료여부 = 'F' THEN EG.담보종료여부	ELSE '1' END)
            =   (CASE WHEN @담보종료여부 = 'F' THEN 'B'				ELSE '1' END)
            OR
                (CASE WHEN @담보종료여부 = 'F' THEN EG.담보종료여부	ELSE '1' END)
            =   (CASE WHEN @담보종료여부 = 'F' THEN 'C'				ELSE '1' END)
            )
	--2016.11.07
	--만기선택시 경매완료 포함
    AND     (
				(CASE WHEN @담보종료여부 = 'T' THEN EG.담보종료여부	ELSE '1' END)
            =   (CASE WHEN @담보종료여부 = 'T' THEN 'T'				ELSE '1' END)
            OR
                (CASE WHEN @담보종료여부 = 'T' THEN EG.담보종료여부	ELSE '1' END)
            =   (CASE WHEN @담보종료여부 = 'T' THEN 'A'				ELSE '1' END)
            )

    ORDER BY BB.순서1
    ;
END
