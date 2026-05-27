
/*************************************************************************************************************
* 변경사항
* 2024.09.12 유정목 수정 : 강현미 팀장 요청
*                           1. '경영인정기' 항목 추가
*                           2. '연금저축', 'CI', '정기', '변액종신' 항목 반영 요청
* ------------------------------------------------------------------------------------------------------------
* exec P_통계_영업일보_총괄  '20221001','20221016', '0000000000', '','','', 'M613334','','','사업단'
* exec P_통계_영업일보_총괄  '20200301','20200320', '0000000000', '','','', 'M230153','','','사업단'
* exec P_통계_영업일보_총괄_bak_20260406  '20250310','20250310', '0000000000', '','','', '','','',''
* select distinct 점포레벨 from 점포마스터 order by 점포레벨
* select * from 점포마스터 order by 점포레벨
*
* 0 회사
* 1 사업단
* 2 본부
* 4 지점
* 5 센터(팀)
* 6 팀
* select distinct 상품종류 from 계약마스터_GA_2V
*************************************************************************************************************/

CREATE PROCEDURE [dbo].[P_통계_영업일보_총괄_bak_20260406]
     @시작일자		VARCHAR(8) = ''			
	,@종료일자		VARCHAR(10) = '' 
	,@점포코드	    VARCHAR(10) = '' 

	,@보험사구분	VARCHAR(20) = ''
	,@보험사코드	VARCHAR(20) = '' 
	,@상품구분		VARCHAR(20) = ''
	,@사원코드      VARCHAR(15) = ''

	,@계약상태		VARCHAR(50) = ''
	,@재직구분		VARCHAR(50) = ''
	,@본사구분		VARCHAR(50) = '' --  사업단 / 본사   
	,@납입방법		VARCHAR(10) = '' -- 월납
AS
	SET NOCOUNT ON;  
	 
	SET @보험사코드 = ISNULL(@보험사코드, '');
	SET @재직구분   = ISNULL(@재직구분, '');
	SET @계약상태   = ISNULL(@계약상태, '');
	SET @사원코드   = ISNULL(@사원코드, '');
	SET @상품구분   = ISNULL(@상품구분, '');
	SET @보험사구분 = ISNULL(@보험사구분, '');
	 
	DECLARE @당월시작일	CHAR(10) 
		    , @권한명	VARCHAR(20) 
		    , @말일		VARCHAR(8)

    -- ***************************************************************************
	-- 당월영업일기준 => 전월 영업일자 구하기
    -- ***************************************************************************
	DECLARE @전월영업종료일		VARCHAR(8)
	        , @전월영업시작일	VARCHAR(8)
	        , @현월영업일수		INT
		    , @당월				CHAR(6)
		    , @전월				CHAR(6)
		    , @전월비여부		CHAR(1) = 'Y'
            , @점포레벨         VARCHAR(10)

	SELECT  @점포레벨 = 점포레벨
    FROM    점포마스터 (NOLOCK)
    WHERE   점포코드 = @점포코드
	
    SET @당월 = LEFT(@시작일자,6)
	  
	
	IF @사원코드 <> ''
    BEGIN
        SELECT	@점포코드 = 직상점포코드 
	    FROM	사원마스터V (NOLOCK)
	    WHERE	사원코드 = @사원코드
    END
	
    -- **********************************************************************************************************************************************************************
    -- //////////////////////////////////////////////////////////  데이터 작업 START ////////////////////////////////////////////////////////////////////////////////////////
    -- **********************************************************************************************************************************************************************
     
	-- DROP TABLE #TMP_실적
	CREATE TABLE #TMP_실적(
		구분           NVARCHAR(10)  NULL
        , 사업단코드   NVARCHAR(15)  NULL
        , 본부코드	   NVARCHAR(15)  NULL
        , 지점코드     NVARCHAR(15)  NULL
        , 센터코드     NVARCHAR(15)  NULL
        , 팀코드       NVARCHAR(15)  NULL
        , 점포코드     VARCHAR(10)   NULL

        , 보험사코드   NVARCHAR(20)  NULL 
        , 보험사명     NVARCHAR(50)  NULL 
        
        , 사원코드     NVARCHAR(20)  NULL
        , 재직구분     NVARCHAR(20)  NULL
        , 계약일자     NVARCHAR(10)  NULL
        , 보험사구분   NVARCHAR(20)  NULL
        , 보종상세     NVARCHAR(50)  NULL
        , 월납화보험료 NUMERIC(18,0) DEFAULT 0 -- 2025.04.03 추가
        , 초회보험료   NUMERIC(18,0) DEFAULT 0
        , 월납보험료   NUMERIC(18,0) DEFAULT 0
        , 계약구분	   VARCHAR(10) 
	)
    
    CREATE TABLE #TMP_보험사(
		보험사코드           NVARCHAR(10)  NULL
        , 보험사명           NVARCHAR(15)  NULL
         
	)

    -- SELECT * FROM 계약마스터_GA_2V (NOLOCK) WHERE 계약일자 >= '20190101'
	SET @납입방법 = CASE 
                        WHEN @납입방법 = '월납' THEN '월납' 
                        ELSE '' 
                    END
    -- ****************************************************
	-- 당월실적
    -- ****************************************************
	IF @본사구분 = '사업단' -- 사업단 입력
	BEGIN
        -- 보험사 INSERT END
        INSERT INTO #TMP_보험사
        SELECT	DISTINCT
                보험사코드 AS 보험사코드
                ,보험사명   AS 보험사명
	    FROM	계약마스터_GA_2V AS A (NOLOCK) 
        INNER JOIN 
                F_ORG_TOPDOWN(@점포코드) AS B 
        ON      A.수금_직상점포 = B.점포코드
		WHERE	계약일자 BETWEEN  @시작일자 AND @종료일자
		AND		ISNULL(보험사구분,'') LIKE CASE @보험사구분	WHEN 'L' THEN '생보'
															WHEN 'N' THEN '손보'
															WHEN ''	 THEN  @보험사구분+'%'
											 END
		AND		ISNULL(보험사코드,'') LIKE CASE @보험사코드	WHEN 'ISR100' THEN 'ISR1%'
															WHEN 'ISR200' THEN 'ISR2%'
															ELSE  @보험사코드+'%'
											 END
		AND		수금사원코드 LIKE ISNULL(@사원코드,'') + '%' 
		AND		계약상태 LIKE ISNULL(@계약상태,'') + '%' 
		AND		납입방법 LIKE @납입방법 + '%'
        -- 보험사 INSERT END


		INSERT INTO #TMP_실적
		SELECT	'당월'
				, 사업단코드
                , 본부코드
                , 지점코드
                , 센터코드
                , 팀코드
                -- , (CASE WHEN 센터코드='' AND 팀코드 <> '' THEN 팀코드 ELSE 센터코드 END) AS 센터코드 
				, A.수금_직상점포 AS 점포코드

                , 보험사코드 AS 보험사코드
                , 보험사명 AS 보험사명

				, 수금사원코드
				, 재직구분
                , 계약일자
                , 보험사구분
                , 상품종류 AS 보종상세 -- 2025.04.08 수정 : 보종상세 > 상품종류
                , (CASE WHEN 납입방법 = '일시납' THEN 0 ELSE 월납화보험료 END) AS 월납화보험료
                , 납입보험료 AS 초회보험료
                , (CASE WHEN 납입방법 = '월납' THEN 납입보험료 ELSE 0 END) AS 월납보험료
				, 계약구분
	    FROM	계약마스터_GA_2V AS A (NOLOCK) 
        INNER JOIN 
                F_ORG_TOPDOWN(@점포코드) AS B 
        ON      A.수금_직상점포 = B.점포코드
		WHERE	계약일자 BETWEEN  @시작일자 AND @종료일자
		AND		ISNULL(보험사구분,'') LIKE CASE @보험사구분	WHEN 'L' THEN '생보'
															WHEN 'N' THEN '손보'
															WHEN ''	 THEN  @보험사구분+'%'
											 END
		AND		ISNULL(보험사코드,'') LIKE CASE @보험사코드	WHEN 'ISR100' THEN 'ISR1%'
															WHEN 'ISR200' THEN 'ISR2%'
															ELSE  @보험사코드+'%'
											 END
		AND		수금사원코드 LIKE ISNULL(@사원코드,'') + '%' 
		AND		계약상태 LIKE ISNULL(@계약상태,'') + '%' 
		AND		납입방법 LIKE @납입방법 + '%'
	END
    ELSE -- ELSE 시작 ****************************************************************************************************************************
	BEGIN
        INSERT INTO #TMP_보험사
        SELECT	DISTINCT
                보험사코드 AS 보험사코드
                ,보험사명   AS 보험사명
        FROM	계약마스터_통계V AS A (NOLOCK)  
		INNER JOIN 
                F_ORG_TOPDOWN(@점포코드) AS B 
        ON      A.수금_직상점포 = B.점포코드  
		WHERE	계약일자 BETWEEN  @시작일자 AND @종료일자
		AND		ISNULL(보험사코드,'') LIKE CASE @보험사코드	WHEN 'ISR100' THEN 'ISR1%'
															WHEN 'ISR200' THEN 'ISR2%'
															ELSE  @보험사코드+'%'
										   END
		AND		보험사구분 LIKE ISNULL(@보험사구분,'') + '%'
		AND		수금사원코드 LIKE ISNULL(@사원코드,'') + '%'
		AND		계약상태 LIKE ISNULL(@계약상태,'') + '%'
		AND		납입주기 LIKE @납입방법 + '%'


		INSERT INTO #TMP_실적
		SELECT	'당월'
				, 수금_사업단 AS 사업단코드
				, 수금_본부 AS 본부코드
				, 수금_지점 AS 지점코드
				, 수금_센터 AS 센터코드  
                --, CASE WHEN ISNULL(수금_센터,'')='' AND ISNULL(수금_팀,'') <> '' THEN 수금_팀 ELSE 수금_센터 END 센터코드
				, 수금_팀 AS 팀코드
				, 수금_직상점포 AS 점포코드
                , 보험사코드 AS 보험사코드
                , 보험사명 AS 보험사명
				, 수금사원코드
				, 재직구분
				, 계약일자
				, 보험사구분
				, 상품종류 AS 보종상세
                , (CASE WHEN 납입주기 = '일시납' THEN 0 ELSE 월납화보험료 END) AS 월납화보험료
				, 원보험료 AS 초회보험료
				, (CASE WHEN 납입주기 = '월납' THEN 원보험료 ELSE 0 END) AS 월납보험료
				, 계약구분
		FROM	계약마스터_통계V AS A (NOLOCK)  
		INNER JOIN 
                F_ORG_TOPDOWN(@점포코드) AS B 
        ON      A.수금_직상점포 = B.점포코드  
		WHERE	계약일자 BETWEEN  @시작일자 AND @종료일자
		AND		ISNULL(보험사코드,'') LIKE CASE @보험사코드	WHEN 'ISR100' THEN 'ISR1%'
															WHEN 'ISR200' THEN 'ISR2%'
															ELSE  @보험사코드+'%'
										   END
		AND		보험사구분 LIKE ISNULL(@보험사구분,'') + '%'
		AND		수금사원코드 LIKE ISNULL(@사원코드,'') + '%'
		AND		계약상태 LIKE ISNULL(@계약상태,'') + '%'
		AND		납입주기 LIKE @납입방법 + '%'	
	END -- End of else **************************************************************************************************************************
	  
	-- IF @전월비여부 = 'N' SELECT @당월='%'
    -- ****************************************************
	-- 상품종류별..
    -- ****************************************************
	IF @상품구분 = '장기'
    BEGIN
        DELETE FROM #TMP_실적 WHERE 계약구분 IN ('자동차','일반')
    END
		
	IF @상품구분 = '자동차'
    BEGIN
        DELETE FROM #TMP_실적 WHERE 계약구분 NOT IN ('자동차')
    END
		
	IF @상품구분 = '일반'
    BEGIN
        DELETE FROM #TMP_실적 WHERE 계약구분 NOT IN ('일반')
    END
	
	IF @재직구분 = '100' -- HU202 : 재직 
    BEGIN
        DELETE FROM #TMP_실적 WHERE 재직구분 NOT IN ('001','100') -- ('재직','위촉')
    END
    
	IF @재직구분 = '101' -- HU202 : 퇴직
    BEGIN
        DELETE FROM #TMP_실적 WHERE 재직구분 NOT IN ('002','101') -- ('퇴직','해촉')
    END
		
	IF @재직구분 = '102' -- HU202 : 후보자
    BEGIN
        DELETE FROM #TMP_실적 WHERE 재직구분 NOT IN ('003','102') -- ('후보자','후보자')
    END
		
	-- *********************************************************************************************************************************************************
    -- 사원별 집계 ///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////// 
    -- *********************************************************************************************************************************************************
    -- SELECT * FROM 계약마스터_GA (NOLOCK) WHERE 증권번호 ='20201185390'
    -- SELECT DISTINCT 보종상세 FROM 계약마스터_통계V (NOLOCK)

	SELECT  사원코드,
            -- 항목 구분 : 생보 *************************************************************************************************************************************** // 시작
            -- 변경사항
            -- 2024.03.29 이단희 담당자 요청 : 변액연금, VA 포함되도록 요청
            -- 2024.09.12 강현미 팀장 요청 : 연금 => '연금저축' 추가, 보장 => 'CI', '정기' 추가, 변액 => '변액종신' 추가
            -- 2024.09.12 강현미 팀장 요청 : 경영인정기 항목 추가
            -- 2026.04.01 강현미 팀장 요청 : CI,정기,연금저축,변액종신,VUL,VA 추가
            -- ----------------------------------------------------------------------------------------------------------------------------------------------------------------
	        SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') THEN 1 ELSE 0 END )           AS 생보_건수,
            SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') THEN 월납화보험료 ELSE 0 END) AS 생보_월납화보험료,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') THEN 초회보험료 ELSE 0 END)   AS 생보_초회보험료,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') THEN 월납보험료 ELSE 0 END)   AS 생보_월납보험료,
			SUM(CASE WHEN 구분 = '전월' AND 보험사구분 IN ('L','생보') THEN 1 ELSE 0 END)            AS 생보_전월건수,
			SUM(CASE WHEN 구분 = '전월' AND 보험사구분 IN ('L','생보') THEN 초회보험료 ELSE 0 END)   AS 생보_전월초회보험료,

			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') AND 보종상세 IN ('연금', '연금저축') THEN 1 ELSE 0 END)                                  AS 생보_연금,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') AND 보종상세 IN ('연금', '연금저축') THEN 초회보험료 ELSE 0 END)                         AS 생보_연금보험료,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') AND 보종상세 = '저축' THEN 1 ELSE 0 END)                                                 AS 생보_저축,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') AND 보종상세 = '저축' THEN 초회보험료 ELSE 0 END)                                        AS 생보_저축보험료,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') AND 보종상세 IN ('보장', 'CI', '정기') THEN 1 ELSE 0 END)                                AS 생보_보장,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') AND 보종상세 IN ('보장', 'CI', '정기') THEN 초회보험료 ELSE 0 END)                       AS 생보_보장보험료,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') AND 보종상세 IN ('종신') THEN 1 ELSE 0 END)                                              AS 생보_종신,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') AND 보종상세 IN ('종신') THEN 초회보험료 ELSE 0 END)                                     AS 생보_종신보험료,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') AND 보종상세 IN ('변액','VUL', 'VA', '변액연금', '변액종신') THEN 1 ELSE 0 END)          AS 생보_변액,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') AND 보종상세 IN ('변액','VUL', 'VA', '변액연금', '변액종신') THEN 초회보험료 ELSE 0 END) AS 생보_변액보험료,
            SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') AND 보종상세 IN ('경영인정기') THEN 1 ELSE 0 END)                                        AS 생보_경영인정기,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') AND 보종상세 IN ('경영인정기') THEN 초회보험료 ELSE 0 END)                               AS 생보_경영인정기보험료,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') AND 보종상세 = '기타' THEN 1 ELSE 0 END)                                                 AS 생보_기타,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') AND 보종상세 = '기타' THEN 초회보험료 ELSE 0 END)                                        AS 생보_기타보험료,


            SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') AND 보종상세 = '변액종신' THEN 1 ELSE 0 END)                                            AS 생보_변액종신,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') AND 보종상세 = '변액종신' THEN 초회보험료 ELSE 0 END)                                   AS 생보_변액종신보험료,
            SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') AND 보종상세 = 'VA' THEN 1 ELSE 0 END)                                                  AS 생보_VA,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') AND 보종상세 = 'VA' THEN 초회보험료 ELSE 0 END)                                         AS 생보_VA보험료,
            SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') AND 보종상세 = 'VUL' THEN 1 ELSE 0 END)                                                 AS 생보_VUL,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') AND 보종상세 = 'VUL' THEN 초회보험료 ELSE 0 END)                                        AS 생보_VUL보험료,
            SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') AND 보종상세 = 'CI' THEN 1 ELSE 0 END)                                                  AS 생보_CI,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') AND 보종상세 = 'CI' THEN 초회보험료 ELSE 0 END)                                         AS 생보_CI보험료,
            SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') AND 보종상세 = '정기' THEN 1 ELSE 0 END)                                                AS 생보_정기,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') AND 보종상세 = '정기' THEN 초회보험료 ELSE 0 END)                                       AS 생보_정기보험료,
            SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') AND 보종상세 = '연금저축' THEN 1 ELSE 0 END)                                            AS 생보_연금저축,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('L','생보') AND 보종상세 = '연금저축' THEN 초회보험료 ELSE 0 END)                                   AS 생보_연금저축보험료,

            -- 항목 구분 : 생보 *************************************************************************************************************************************** // 종료
														
            -- 항목 구분 : 손보 *************************************************************************************************************************************** // 시작
            -- 변경사항
            -- 2025.04.08 수정 : 손보 : 보종상세 -> 계약구분
            -- ----------------------------------------------------------------------------------------------------------------------------------------------------------------
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('N','손보') AND 계약구분 NOT IN ('자동차','일반')  THEN 1 ELSE 0 END )           AS 손보_건수,
            SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('N','손보') AND 계약구분 NOT IN ('자동차','일반')  THEN 월납화보험료 ELSE 0 END) AS 손보_월납화보험료,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('N','손보') AND 계약구분 NOT IN ('자동차','일반')  THEN 초회보험료 ELSE 0 END)   AS 손보_초회보험료,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('N','손보') AND 계약구분 NOT IN ('자동차','일반')  THEN 월납보험료 ELSE 0 END)   AS 손보_월납보험료,
			SUM(CASE WHEN 구분 = '전월' AND 보험사구분 IN ('N','손보') AND 계약구분 NOT IN ('자동차','일반')  THEN 1 ELSE 0 END)            AS 손보_전월건수,
			SUM(CASE WHEN 구분 = '전월' AND 보험사구분 IN ('N','손보') AND 계약구분 NOT IN ('자동차','일반')  THEN 초회보험료 ELSE 0 END)   AS 손보_전월초회보험료,
																    
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('N','손보') AND 보종상세 IN ('연금','연금성') THEN 1 ELSE 0 END)             AS 손보_연금,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('N','손보') AND 보종상세 IN ('연금','연금성') THEN 초회보험료 ELSE 0 END)    AS 손보_연금보험료,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('N','손보') AND 보종상세 IN ('저축','저축성') THEN 1 ELSE 0 END)             AS 손보_저축,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('N','손보') AND 보종상세 IN ('저축','저축성') THEN 초회보험료 ELSE 0 END)    AS 손보_저축보험료,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('N','손보') AND 보종상세 = '보장' THEN 1 ELSE 0 END)                         AS 손보_보장,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('N','손보') AND 보종상세 = '보장' THEN 초회보험료 ELSE 0 END)                AS 손보_보장보험료,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('N','손보') AND 보종상세 IN ('재물','재물성') THEN 1 ELSE 0 END)             AS 손보_재물,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('N','손보') AND 보종상세 IN ('재물','재물성') THEN 초회보험료 ELSE 0 END)    AS 손보_재물보험료, 
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('N','손보') AND 보종상세 = '기타' THEN 1 ELSE 0 END)                         AS 손보_기타,
			SUM(CASE WHEN 구분 = '당월' AND 보험사구분 IN ('N','손보') AND 보종상세 = '기타' THEN 초회보험료 ELSE 0 END)                AS 손보_기타보험료,
            -- 항목 구분 : 손보 *************************************************************************************************************************************** // 종료

            -- 항목 구분 : 자동차 ************************************************************************************************************************************* // 시작
            -- 변경사항
            -- 2025.04.08 수정 : 보종상세 -> 계약구분
            -- ----------------------------------------------------------------------------------------------------------------------------------------------------------------
			SUM(CASE WHEN 구분 = '당월' AND 계약구분 ='자동차' THEN 1 ELSE 0 END )         AS 자동차_건수,
			SUM(CASE WHEN 구분 = '당월' AND 계약구분 ='자동차' THEN 초회보험료 ELSE 0 END) AS 자동차_원수보험료, 
			SUM(CASE WHEN 구분 = '전월' AND 계약구분 ='자동차' THEN 1 ELSE 0 END)          AS 자동차_전월건수,
			SUM(CASE WHEN 구분 = '전월' AND 계약구분 ='자동차' THEN 초회보험료 ELSE 0 END) AS 자동차_전월원수보험료,

			SUM(CASE WHEN 구분 = '당월' AND 계약구분 ='일반' THEN 1 ELSE 0 END )         AS 일반_건수,
			SUM(CASE WHEN 구분 = '당월' AND 계약구분 ='일반' THEN 초회보험료 ELSE 0 END) AS 일반_원수보험료, 
			SUM(CASE WHEN 구분 = '전월' AND 계약구분 ='일반' THEN 1 ELSE 0 END)          AS 일반_전월건수,
			SUM(CASE WHEN 구분 = '전월' AND 계약구분 ='일반' THEN 초회보험료 ELSE 0 END) AS 일반_전월원수보험료
            -- 항목 구분 : 자동차 ************************************************************************************************************************************* // 종료
	INTO	#TMP_사원합계
	FROM	#TMP_실적
	GROUP BY 사원코드
    -- DROP TABLE #TMP_사원합계
	 
   -- DROP TABLE #TMP_사원별합계
    CREATE TABLE #TMP_사원별합계(
        사업단코드                    VARCHAR(10)   NULL,
        본부코드                      VARCHAR(10)   NULL,
        지점코드                      VARCHAR(10)   NULL,
        센터코드                      VARCHAR(10)   NULL,
        팀코드                        VARCHAR(10)   NULL,
        사업단명                      VARCHAR(80)   NULL,
        본부명                        VARCHAR(80)   NULL,
        지점명                        VARCHAR(80)   NULL,
        센터명                        VARCHAR(80)   NULL,
        팀명                          VARCHAR(80)   NULL,
        사원코드                      VARCHAR(10)   NULL,
        사원명                        VARCHAR(80)   NULL,
        재직구분                      VARCHAR(10)   NULL,
        당월재적                      NUMERIC(18,0) DEFAULT 0,
        가동율                        NUMERIC(5,1),
        순서                          NUMERIC(18,0) DEFAULT 0,
        순서4						  NUMERIC(18,0) DEFAULT 0,
        점포레벨                      INT           DEFAULT 9,
        점포코드                      VARCHAR(10)   NULL,

        당월가동			    	  NUMERIC(13,0) DEFAULT 0,
        전월가동			    	  NUMERIC(13,0) DEFAULT 0,	

        생보_건수			    	  NUMERIC(13,0) DEFAULT 0,
        생보_월납화보험료	    	  NUMERIC(13,0) DEFAULT 0, -- 2025.04.03 추가
        생보_초회보험료		    	  NUMERIC(13,0) DEFAULT 0,
        생보_월납보험료	     	      NUMERIC(13,0) DEFAULT 0,
        생보_전월건수     	  		  NUMERIC(13,0) DEFAULT 0,
        생보_전월초회보험료 	   	  NUMERIC(13,0) DEFAULT 0,
        생보_연금    		    	  NUMERIC(13,0) DEFAULT 0,
        생보_연금보험료 		 	  NUMERIC(13,0) DEFAULT 0,
        생보_저축 				 	  NUMERIC(13,0) DEFAULT 0,
        생보_저축보험료 		 	  NUMERIC(13,0) DEFAULT 0,
        생보_보장 			    	  NUMERIC(13,0) DEFAULT 0,
        생보_보장보험료 		 	  NUMERIC(13,0) DEFAULT 0,
        생보_종신 				 	  NUMERIC(13,0) DEFAULT 0,
        생보_종신보험료 		 	  NUMERIC(13,0) DEFAULT 0,
        생보_변액 			    	  NUMERIC(13,0) DEFAULT 0,
        생보_변액보험료 		 	  NUMERIC(13,0) DEFAULT 0,
        생보_경영인정기               NUMERIC(13,0) DEFAULT 0,
        생보_경영인정기보험료         NUMERIC(13,0) DEFAULT 0,
        생보_기타 				 	  NUMERIC(13,0) DEFAULT 0,
        생보_기타보험료 	 	 	  NUMERIC(13,0) DEFAULT 0,
        생보_변액종신                 NUMERIC(13,0) DEFAULT 0,
        생보_변액종신보험료           NUMERIC(13,0) DEFAULT 0,
        생보_VA                       NUMERIC(13,0) DEFAULT 0,
        생보_VA보험료                 NUMERIC(13,0) DEFAULT 0,
        생보_VUL                      NUMERIC(13,0) DEFAULT 0,
        생보_VUL보험료                NUMERIC(13,0) DEFAULT 0,
        생보_CI                       NUMERIC(13,0) DEFAULT 0,
        생보_CI보험료                 NUMERIC(13,0) DEFAULT 0,
        생보_정기                     NUMERIC(13,0) DEFAULT 0,
        생보_정기보험료               NUMERIC(13,0) DEFAULT 0,
        생보_연금저축                 NUMERIC(13,0) DEFAULT 0,
        생보_연금저축보험료           NUMERIC(13,0) DEFAULT 0,

        손보_건수 			    	  NUMERIC(13,0) DEFAULT 0,
        손보_월납화보험료 		 	  NUMERIC(13,0) DEFAULT 0, -- 2025.04.03 추가
        손보_초회보험료 		 	  NUMERIC(13,0) DEFAULT 0,
        손보_월납보험료 	     	  NUMERIC(13,0) DEFAULT 0,
        손보_전월건수      	  		  NUMERIC(13,0) DEFAULT 0,
        손보_전월초회보험료 	   	  NUMERIC(13,0) DEFAULT 0,
        손보_연금 			    	  NUMERIC(13,0) DEFAULT 0,
        손보_연금보험료 		 	  NUMERIC(13,0) DEFAULT 0,
        손보_저축 				 	  NUMERIC(13,0) DEFAULT 0,
        손보_저축보험료 		 	  NUMERIC(13,0) DEFAULT 0,
        손보_보장 			    	  NUMERIC(13,0) DEFAULT 0,
        손보_보장보험료 		 	  NUMERIC(13,0) DEFAULT 0,
        손보_재물 				 	  NUMERIC(13,0) DEFAULT 0,
        손보_재물보험료  		 	  NUMERIC(13,0) DEFAULT 0,
        손보_기타 			    	  NUMERIC(13,0) DEFAULT 0,
        손보_기타보험료 		 	  NUMERIC(13,0) DEFAULT 0,
        자동차_건수 		    	  NUMERIC(13,0) DEFAULT 0,
        자동차_원수보험료 	    	  NUMERIC(13,0) DEFAULT 0,
        자동차_전월건수 	      	  NUMERIC(13,0) DEFAULT 0,
        자동차_전월원수보험료   	  NUMERIC(13,0) DEFAULT 0,
        일반_건수 			    	  NUMERIC(13,0) DEFAULT 0,
        일반_원수보험료 		 	  NUMERIC(13,0) DEFAULT 0,
        일반_전월건수 		       	  NUMERIC(13,0) DEFAULT 0,
        일반_전월원수보험료	   		  NUMERIC(13,0) DEFAULT 0
    )

	INSERT INTO #TMP_사원별합계 
	SELECT	B.사업단, B.본부, B.지점,B.센터, B.팀
            , B.사업단명, B.본부명, B.지점명, ISNULL(B.센터명,'') AS 센터명, ISNULL(B.팀명,'') AS 팀명
	        , B.사원코드
            , (B.사원명+'['+B.사원코드+']') AS 사원명
            , B.재직구분
            , 0 AS 당월재적
            , 0 AS 가동율
            , 9 AS 순서
            , 10 AS 순서4
            , 99 AS 점포레벨
            , B.직상점포코드
            , (CASE WHEN 생보_건수 + 손보_건수 > 0         THEN 1 ELSE 0 END) AS 당월가동
            , (CASE WHEN 생보_전월건수 + 손보_전월건수 > 0 THEN 1 ELSE 0 END) AS 전월가동
            , A.생보_건수
            , A.생보_월납화보험료
			, A.생보_초회보험료		    
			, A.생보_월납보험료	     	
			, A.생보_전월건수     	  	
			, A.생보_전월초회보험료 	
			, A.생보_연금    		    
			, A.생보_연금보험료 		
			, A.생보_저축 				
			, A.생보_저축보험료 		
			, A.생보_보장 			    
			, A.생보_보장보험료 		
			, A.생보_종신 				
			, A.생보_종신보험료 		
			, A.생보_변액 			    
			, A.생보_변액보험료
            , A.생보_경영인정기
            , A.생보_경영인정기보험료
			, A.생보_기타 				
			, A.생보_기타보험료

            , A.생보_변액종신
            , A.생보_변액종신보험료
            , A.생보_VA
            , A.생보_VA보험료
            , A.생보_VUL
            , A.생보_VUL보험료
            , A.생보_CI
            , A.생보_CI보험료
            , A.생보_정기
            , A.생보_정기보험료
            , A.생보_연금저축
            , A.생보_연금저축보험료
            
			, A.손보_건수 	
            , A.손보_월납화보험료
			, A.손보_초회보험료 		
			, A.손보_월납보험료 	    
			, A.손보_전월건수      	  	
			, A.손보_전월초회보험료 	
			, A.손보_연금 			    
			, A.손보_연금보험료 		
			, A.손보_저축 				
			, A.손보_저축보험료 		
			, A.손보_보장 			    
			, A.손보_보장보험료 		
			, A.손보_재물 				
			, A.손보_재물보험료  		
			, A.손보_기타 			    
			, A.손보_기타보험료 		
			, A.자동차_건수 		    
			, A.자동차_원수보험료 	    
			, A.자동차_전월건수 	    
			, A.자동차_전월원수보험료   
			, A.일반_건수 			    
			, A.일반_원수보험료 		
			, A.일반_전월건수 		    
			, A.일반_전월원수보험료	   	
	FROM	#TMP_사원합계 AS A
	INNER JOIN
            사원마스터V AS B (NOLOCK)
    ON	    A.사원코드 = B.사원코드 
	 
    -- ********************************************************************************************************************************************************************
    -- //////////////////////////////////////////////////////////  데이터 작업 end ////////////////////////////////////////////////////////////////////////////////////////
    -- ********************************************************************************************************************************************************************


    -- ********************************************************************************************************************************************************************
    -- //////////////////////////////////////////////////////////  사업단 / 본부/지사/지점/팀 합계 금액 작업 START ////////////////////////////////////////////////////////
    -- ********************************************************************************************************************************************************************
    -- DROP TABLE #TMP_사원조직별합계
    CREATE TABLE #TMP_사원조직별합계(
        사업단코드                    VARCHAR(10)   NULL,
        본부코드                      VARCHAR(10)   NULL,
        지점코드                      VARCHAR(10)   NULL,
        센터코드                      VARCHAR(10)   NULL,
        팀코드                        VARCHAR(10)   NULL,
        사업단명                      VARCHAR(100)  NULL,
        본부명                        VARCHAR(100)  NULL,
        지점명                        VARCHAR(100)  NULL,
        센터명                        VARCHAR(100)  NULL,
        팀명                          VARCHAR(100)  NULL,
        사원코드                      VARCHAR(10)   NULL,
        사원명                        VARCHAR(80)   NULL,
        재직구분                      VARCHAR(10)   NULL,
        당월재적                      NUMERIC(18,0) DEFAULT 0,
        가동율                        NUMERIC(5,1),
        순서                          NUMERIC(18,0) DEFAULT 0, 
        순서4                         NUMERIC(18,0) DEFAULT 0, 
        점포레벨                      INT           DEFAULT 9,
        점포코드                      VARCHAR(10)   NULL,

        당월가동			    	  NUMERIC(13,0) DEFAULT 0,
        전월가동			    	  NUMERIC(13,0) DEFAULT 0,	

        생보_건수			    	  NUMERIC(13,0) DEFAULT 0,
        생보_월납화보험료	    	  NUMERIC(13,0) DEFAULT 0, -- 2025.04.03 추가
        생보_초회보험료		    	  NUMERIC(13,0) DEFAULT 0,
        생보_월납보험료	     	      NUMERIC(13,0) DEFAULT 0,
        생보_전월건수     	  		  NUMERIC(13,0) DEFAULT 0,
        생보_전월초회보험료 	   	  NUMERIC(13,0) DEFAULT 0,
        생보_연금    		    	  NUMERIC(13,0) DEFAULT 0,
        생보_연금보험료 		 	  NUMERIC(13,0) DEFAULT 0,
        생보_저축 				 	  NUMERIC(13,0) DEFAULT 0,
        생보_저축보험료 		 	  NUMERIC(13,0) DEFAULT 0,
        생보_보장 			    	  NUMERIC(13,0) DEFAULT 0,
        생보_보장보험료 		 	  NUMERIC(13,0) DEFAULT 0,
        생보_종신 				 	  NUMERIC(13,0) DEFAULT 0,
        생보_종신보험료 		 	  NUMERIC(13,0) DEFAULT 0,
        생보_변액 			    	  NUMERIC(13,0) DEFAULT 0,
        생보_변액보험료 		 	  NUMERIC(13,0) DEFAULT 0,
        생보_경영인정기               NUMERIC(13,0) DEFAULT 0,
        생보_경영인정기보험료         NUMERIC(13,0) DEFAULT 0,
        생보_기타 				 	  NUMERIC(13,0) DEFAULT 0,
        생보_기타보험료 	 	 	  NUMERIC(13,0) DEFAULT 0,

        생보_변액종신                 NUMERIC(13,0) DEFAULT 0,
        생보_변액종신보험료           NUMERIC(13,0) DEFAULT 0,
        생보_VA                       NUMERIC(13,0) DEFAULT 0,
        생보_VA보험료                 NUMERIC(13,0) DEFAULT 0,
        생보_VUL                      NUMERIC(13,0) DEFAULT 0,
        생보_VUL보험료                NUMERIC(13,0) DEFAULT 0,
        생보_CI                       NUMERIC(13,0) DEFAULT 0,
        생보_CI보험료                 NUMERIC(13,0) DEFAULT 0,
        생보_정기                     NUMERIC(13,0) DEFAULT 0,
        생보_정기보험료               NUMERIC(13,0) DEFAULT 0,
        생보_연금저축                 NUMERIC(13,0) DEFAULT 0,
        생보_연금저축보험료         NUMERIC(13,0) DEFAULT 0,

        손보_건수 			    	  NUMERIC(13,0) DEFAULT 0,
        손보_월납화보험료 		 	  NUMERIC(13,0) DEFAULT 0, -- 2025.04.03 추가
        손보_초회보험료 		 	  NUMERIC(13,0) DEFAULT 0,
        손보_월납보험료 	     	  NUMERIC(13,0) DEFAULT 0,
        손보_전월건수      	  		  NUMERIC(13,0) DEFAULT 0,
        손보_전월초회보험료 	   	  NUMERIC(13,0) DEFAULT 0,
        손보_연금 			    	  NUMERIC(13,0) DEFAULT 0,
        손보_연금보험료 		 	  NUMERIC(13,0) DEFAULT 0,
        손보_저축 				 	  NUMERIC(13,0) DEFAULT 0,
        손보_저축보험료 		 	  NUMERIC(13,0) DEFAULT 0,
        손보_보장 			    	  NUMERIC(13,0) DEFAULT 0,
        손보_보장보험료 		 	  NUMERIC(13,0) DEFAULT 0,
        손보_재물 				 	  NUMERIC(13,0) DEFAULT 0,
        손보_재물보험료  		 	  NUMERIC(13,0) DEFAULT 0,
        손보_기타 			    	  NUMERIC(13,0) DEFAULT 0,
        손보_기타보험료 		 	  NUMERIC(13,0) DEFAULT 0,
        자동차_건수 		    	  NUMERIC(13,0) DEFAULT 0,
        자동차_원수보험료 	    	  NUMERIC(13,0) DEFAULT 0,
        자동차_전월건수 	      	  NUMERIC(13,0) DEFAULT 0,
        자동차_전월원수보험료   	  NUMERIC(13,0) DEFAULT 0,
        일반_건수 			    	  NUMERIC(13,0) DEFAULT 0,
        일반_원수보험료 		 	  NUMERIC(13,0) DEFAULT 0,
        일반_전월건수 		       	  NUMERIC(13,0) DEFAULT 0,
        일반_전월원수보험료	   		  NUMERIC(13,0) DEFAULT 0
    )
     
	-- 회사전체
    IF (@점포코드 ='0000000000')
    BEGIN
        -- DROP TABLE #전체합계
        INSERT INTO #TMP_사원조직별합계
        SELECT  '0000000000' AS 사업단코드
                , '' AS 본부코드
                , '' AS 지점코드
                , '' AS 센터코드
                , '' AS 팀코드
                , ' 회사계 ' AS 사업단명
                , '' AS 본부명
                , '' AS 지점명
                , '' AS 센터명
                , '' AS 팀명
                , '' AS 사원코드
                , '' AS 사원명
                , '' AS 재직구분
                , 0 AS 당월재적
                , 0 AS 가동율
                , 0 AS 순서
                , 0 AS 순서4
                , 0 AS 조직레벨
                , '0000000000' AS 점포코드
                , SUM(당월가동) AS 당월가동
                , SUM(전월가동) AS 전월가동
                -- 생보 **************************************************
                , SUM(생보_건수)             AS 생보_건수
                , SUM(생보_월납화보험료)     AS 생보_월납화보험료
                , SUM(생보_초회보험료)       AS 생보_초회보험료
                , SUM(생보_월납보험료)       AS 생보_월납보험료
                , SUM(생보_전월건수)         AS 생보_전월건수
                , SUM(생보_전월초회보험료)   AS 생보_전월초회보험료
                , SUM(생보_연금)             AS 생보_연금
                , SUM(생보_연금보험료)       AS 생보_연금보험료
                , SUM(생보_저축)             AS 생보_저축
                , SUM(생보_저축보험료)       AS 생보_저축보험료
                , SUM(생보_보장)             AS 생보_보장
                , SUM(생보_보장보험료)       AS 생보_보장보험료
                , SUM(생보_종신)             AS 생보_종신
                , SUM(생보_종신보험료)       AS 생보_종신보험료
                , SUM(생보_변액)             AS 생보_변액
                , SUM(생보_변액보험료)       AS 생보_변액보험료
                , SUM(생보_경영인정기)       AS 생보_경영인정기
                , SUM(생보_경영인정기보험료) AS 생보_경영인정기보험료
                , SUM(생보_기타)             AS 생보_기타
                , SUM(생보_기타보험료)       AS 생보_기타보험료

                , SUM(생보_변액종신)              AS 생보_변액종신
                , SUM(생보_변액종신보험료)        AS 생보_변액종신보험료
                , SUM(생보_VA)                    AS 생보_VA
                , SUM(생보_VA보험료)              AS 생보_VA보험료
                , SUM(생보_VUL)                   AS 생보_VUL
                , SUM(생보_VUL보험료)             AS 생보_VUL보험료
                , SUM(생보_CI)                    AS 생보_CI
                , SUM(생보_CI보험료)              AS 생보_CI보험료
                , SUM(생보_정기)                  AS 생보_정기
                , SUM(생보_정기보험료)            AS 생보_정기보험료
                , SUM(생보_연금저축)              AS 생보_연금저축
                , SUM(생보_연금저축보험료)        AS 생보_연금저축보험료


                -- 손보 **************************************************
                , SUM(손보_건수)             AS 손보_건수
                , SUM(손보_월납화보험료)     AS 손보_월납화보험료
                , SUM(손보_초회보험료)       AS 손보_초회보험료
                , SUM(손보_월납보험료)       AS 손보_월납보험료
                , SUM(손보_전월건수)         AS 손보_전월건수
                , SUM(손보_전월초회보험료)   AS 손보_전월초회보험료
                , SUM(손보_연금)             AS 손보_연금
                , SUM(손보_연금보험료)       AS 손보_연금보험료
                , SUM(손보_저축)             AS 손보_저축
                , SUM(손보_저축보험료)       AS 손보_저축보험료
                , SUM(손보_보장)             AS 손보_보장
                , SUM(손보_보장보험료)       AS 손보_보장보험료
                , SUM(손보_재물)             AS 손보_재물
                , SUM(손보_재물보험료)       AS 손보_재물보험료
                , SUM(손보_기타)             AS 손보_기타
                , SUM(손보_기타보험료)       AS 손보_기타보험료
                -- 자동차 ************************************************
                , SUM(자동차_건수)           AS 자동차_건수
                , SUM(자동차_원수보험료)     AS 자동차_원수보험료
                , SUM(자동차_전월건수)       AS 자동차_전월건수
                , SUM(자동차_전월원수보험료) AS 자동차_전월원수보험료
                , SUM(일반_건수)             AS 일반_건수
                , SUM(일반_원수보험료)       AS 일반_원수보험료
                , SUM(일반_전월건수)         AS 일반_전월건수
                , SUM(일반_전월원수보험료)   AS 일반_전월원수보험료
        FROM	#TMP_사원별합계
    END -- End of if : 점포코드
	
    -- 1-1. 팀 합계금액 조회 
    IF (@점포레벨 <= 6) 
    BEGIN
        INSERT INTO #TMP_사원조직별합계
        SELECT	사업단코드
                , 본부코드
                , 지점코드
                , 센터코드
                , 팀코드 
                , 사업단명
                , 본부명
                , 지점명
                , 센터명
                , 팀명
                , '' AS 사원코드
                , '' AS 사원명
                , '' AS 재직구분
                , 0 AS 당월재적
                , 0 AS 가동율
                , 0 AS 순서
                , 5 AS 순서4
                , 6 AS 조직레벨
                , 팀코드 AS 점포코드
                , SUM(당월가동) AS 당월가동
                , SUM(전월가동) AS 전월가동
                -- 생보 **************************************************
                , SUM(생보_건수)             AS 생보_건수
                , SUM(생보_월납화보험료)     AS 생보_월납화보험료
                , SUM(생보_초회보험료)       AS 생보_초회보험료
                , SUM(생보_월납보험료)       AS 생보_월납보험료
                , SUM(생보_전월건수)         AS 생보_전월건수
                , SUM(생보_전월초회보험료)   AS 생보_전월초회보험료
                , SUM(생보_연금)             AS 생보_연금
                , SUM(생보_연금보험료)       AS 생보_연금보험료
                , SUM(생보_저축)             AS 생보_저축
                , SUM(생보_저축보험료)       AS 생보_저축보험료
                , SUM(생보_보장)             AS 생보_보장
                , SUM(생보_보장보험료)       AS 생보_보장보험료
                , SUM(생보_종신)             AS 생보_종신
                , SUM(생보_종신보험료)       AS 생보_종신보험료
                , SUM(생보_변액)             AS 생보_변액
                , SUM(생보_변액보험료)       AS 생보_변액보험료
                , SUM(생보_경영인정기)       AS 생보_경영인정기
                , SUM(생보_경영인정기보험료) AS 생보_경영인정기보험료
                , SUM(생보_기타)             AS 생보_기타
                , SUM(생보_기타보험료)       AS 생보_기타보험료

                , SUM(생보_변액종신)         AS 생보_변액종신
                , SUM(생보_변액종신보험료)   AS 생보_변액종신보험료
                , SUM(생보_VA)               AS 생보_VA
                , SUM(생보_VA보험료)         AS 생보_VA보험료
                , SUM(생보_VUL)              AS 생보_VUL
                , SUM(생보_VUL보험료)        AS 생보_VUL보험료
                , SUM(생보_CI)               AS 생보_CI
                , SUM(생보_CI보험료)         AS 생보_CI보험료
                , SUM(생보_정기)             AS 생보_정기
                , SUM(생보_정기보험료)       AS 생보_정기보험료
                , SUM(생보_연금저축)         AS 생보_연금저축
                , SUM(생보_연금저축보험료)   AS 생보_연금저축보험료
                -- 손보 **************************************************
                , SUM(손보_건수)             AS 손보_건수
                , SUM(손보_월납화보험료)     AS 손보_월납화보험료
                , SUM(손보_초회보험료)       AS 손보_초회보험료
                , SUM(손보_월납보험료)       AS 손보_월납보험료
                , SUM(손보_전월건수)         AS 손보_전월건수
                , SUM(손보_전월초회보험료)   AS 손보_전월초회보험료
                , SUM(손보_연금)             AS 손보_연금
                , SUM(손보_연금보험료)       AS 손보_연금보험료
                , SUM(손보_저축)             AS 손보_저축
                , SUM(손보_저축보험료)       AS 손보_저축보험료
                , SUM(손보_보장)             AS 손보_보장
                , SUM(손보_보장보험료)       AS 손보_보장보험료
                , SUM(손보_재물)             AS 손보_재물
                , SUM(손보_재물보험료)       AS 손보_재물보험료
                , SUM(손보_기타)             AS 손보_기타
                , SUM(손보_기타보험료)       AS 손보_기타보험료
                -- 자동차 ************************************************
                , SUM(자동차_건수)           AS 자동차_건수
                , SUM(자동차_원수보험료)     AS 자동차_원수보험료
                , SUM(자동차_전월건수)       AS 자동차_전월건수
                , SUM(자동차_전월원수보험료) AS 자동차_전월원수보험료
                , SUM(일반_건수)             AS 일반_건수
                , SUM(일반_원수보험료)       AS 일반_원수보험료
                , SUM(일반_전월건수)         AS 일반_전월건수
                , SUM(일반_전월원수보험료)   AS 일반_전월원수보험료
        FROM	#TMP_사원별합계 
        WHERE   팀코드 <> '' 
        GROUP BY 사업단코드,본부코드, 지점코드, 센터코드, 팀코드,사업단명,  본부명, 지점명, 센터명, 팀명
    END -- End of if : 6

	-- 2-1. 센터 합계금액 조회
	IF (@점포레벨 <= 5)
    BEGIN
        INSERT INTO #TMP_사원조직별합계
        SELECT	사업단코드, 본부코드, 지점코드, 센터코드, '' AS 팀코드 
                ,사업단명, 본부명, 지점명, 센터명, '' AS 팀명
                , '' AS 사원코드
                , '' AS 사원명
                , '' AS 재직구분
                , 0 AS 당월재적
                , 0 AS 가동율
                , 0 AS 순서
                , 4 AS 순서4
                , 5 AS 조직레벨
                , 센터코드 AS 점포코드
                , SUM(당월가동) AS 당월가동
                , SUM(전월가동) AS 전월가동
                -- 생보 **************************************************
                , SUM(생보_건수)             AS 생보_건수
                , SUM(생보_월납화보험료)     AS 생보_월납화보험료
                , SUM(생보_초회보험료)       AS 생보_초회보험료
                , SUM(생보_월납보험료)       AS 생보_월납보험료
                , SUM(생보_전월건수)         AS 생보_전월건수
                , SUM(생보_전월초회보험료)   AS 생보_전월초회보험료
                , SUM(생보_연금)             AS 생보_연금
                , SUM(생보_연금보험료)       AS 생보_연금보험료
                , SUM(생보_저축)             AS 생보_저축
                , SUM(생보_저축보험료)       AS 생보_저축보험료
                , SUM(생보_보장)             AS 생보_보장
                , SUM(생보_보장보험료)       AS 생보_보장보험료
                , SUM(생보_종신)             AS 생보_종신
                , SUM(생보_종신보험료)       AS 생보_종신보험료
                , SUM(생보_변액)             AS 생보_변액
                , SUM(생보_변액보험료)       AS 생보_변액보험료
                , SUM(생보_경영인정기)       AS 생보_경영인정기
                , SUM(생보_경영인정기보험료) AS 생보_경영인정기보험료
                , SUM(생보_기타)             AS 생보_기타
                , SUM(생보_기타보험료)       AS 생보_기타보험료

                , SUM(생보_변액종신)         AS 생보_변액종신
                , SUM(생보_변액종신보험료)   AS 생보_변액종신보험료
                , SUM(생보_VA)               AS 생보_VA
                , SUM(생보_VA보험료)         AS 생보_VA보험료
                , SUM(생보_VUL)              AS 생보_VUL
                , SUM(생보_VUL보험료)        AS 생보_VUL보험료
                , SUM(생보_CI)               AS 생보_CI
                , SUM(생보_CI보험료)         AS 생보_CI보험료
                , SUM(생보_정기)             AS 생보_정기
                , SUM(생보_정기보험료)       AS 생보_정기보험료
                , SUM(생보_연금저축)         AS 생보_연금저축
                , SUM(생보_연금저축보험료)   AS 생보_연금저축보험료
                -- 손보 **************************************************
                , SUM(손보_건수)             AS 손보_건수
                , SUM(손보_월납화보험료)     AS 손보_월납화보험료
                , SUM(손보_초회보험료)       AS 손보_초회보험료
                , SUM(손보_월납보험료)       AS 손보_월납보험료
                , SUM(손보_전월건수)         AS 손보_전월건수
                , SUM(손보_전월초회보험료)   AS 손보_전월초회보험료
                , SUM(손보_연금)             AS 손보_연금
                , SUM(손보_연금보험료)       AS 손보_연금보험료
                , SUM(손보_저축)             AS 손보_저축
                , SUM(손보_저축보험료)       AS 손보_저축보험료
                , SUM(손보_보장)             AS 손보_보장
                , SUM(손보_보장보험료)       AS 손보_보장보험료
                , SUM(손보_재물)             AS 손보_재물
                , SUM(손보_재물보험료)       AS 손보_재물보험료
                , SUM(손보_기타)             AS 손보_기타
                , SUM(손보_기타보험료)       AS 손보_기타보험료
                -- 자동차 ************************************************
                , SUM(자동차_건수)           AS 자동차_건수
                , SUM(자동차_원수보험료)     AS 자동차_원수보험료
                , SUM(자동차_전월건수)       AS 자동차_전월건수
                , SUM(자동차_전월원수보험료) AS 자동차_전월원수보험료
                , SUM(일반_건수)             AS 일반_건수
                , SUM(일반_원수보험료)       AS 일반_원수보험료
                , SUM(일반_전월건수)         AS 일반_전월건수
                , SUM(일반_전월원수보험료)   AS 일반_전월원수보험료
        FROM	#TMP_사원별합계 
        WHERE   (센터코드 <> '' )
        GROUP BY 사업단코드, 본부코드, 지점코드, 센터코드, 사업단명,  본부명, 지점명, 센터명
    END -- End of if : 5

	-- 3-1. 지점 합계금액 조회
	IF (@점포레벨 <= 4)
    BEGIN
        INSERT INTO #TMP_사원조직별합계
        SELECT	사업단코드
                , 본부코드
                , 지점코드
                , '' AS 센터코드
                , '' AS 팀코드
                , 사업단명
                , 본부명
                , 지점명
                , '' AS 센터명
                , '' AS 팀명
                , '' AS 사원코드
                , '' AS 사원명
                , '' AS 재직구분
                , 0 AS 당월재적
                , 0 AS 가동율
                , 0 AS 순서
                , 3 AS 순서4
                , 4 AS 조직레벨
                , 지점코드 AS 점포코드
                , SUM(당월가동) AS 당월가동
                , SUM(전월가동) AS 전월가동
                -- 생보 **************************************************
                , SUM(생보_건수)             AS 생보_건수
                , SUM(생보_월납화보험료)     AS 생보_월납화보험료
                , SUM(생보_초회보험료)       AS 생보_초회보험료
                , SUM(생보_월납보험료)       AS 생보_월납보험료
                , SUM(생보_전월건수)         AS 생보_전월건수
                , SUM(생보_전월초회보험료)   AS 생보_전월초회보험료
                , SUM(생보_연금)             AS 생보_연금
                , SUM(생보_연금보험료)       AS 생보_연금보험료
                , SUM(생보_저축)             AS 생보_저축
                , SUM(생보_저축보험료)       AS 생보_저축보험료
                , SUM(생보_보장)             AS 생보_보장
                , SUM(생보_보장보험료)       AS 생보_보장보험료
                , SUM(생보_종신)             AS 생보_종신
                , SUM(생보_종신보험료)       AS 생보_종신보험료
                , SUM(생보_변액)             AS 생보_변액
                , SUM(생보_변액보험료)       AS 생보_변액보험료
                , SUM(생보_경영인정기)       AS 생보_경영인정기
                , SUM(생보_경영인정기보험료) AS 생보_경영인정기보험료
                , SUM(생보_기타)             AS 생보_기타
                , SUM(생보_기타보험료)       AS 생보_기타보험료

                , SUM(생보_변액종신)         AS 생보_변액종신
                , SUM(생보_변액종신보험료)   AS 생보_변액종신보험료
                , SUM(생보_VA)               AS 생보_VA
                , SUM(생보_VA보험료)         AS 생보_VA보험료
                , SUM(생보_VUL)              AS 생보_VUL
                , SUM(생보_VUL보험료)        AS 생보_VUL보험료
                , SUM(생보_CI)               AS 생보_CI
                , SUM(생보_CI보험료)         AS 생보_CI보험료
                , SUM(생보_정기)             AS 생보_정기
                , SUM(생보_정기보험료)       AS 생보_정기보험료
                , SUM(생보_연금저축)         AS 생보_연금저축
                , SUM(생보_연금저축보험료)   AS 생보_연금저축보험료
                -- 손보 **************************************************
                , SUM(손보_건수)             AS 손보_건수
                , SUM(손보_월납화보험료)     AS 손보_월납화보험료
                , SUM(손보_초회보험료)       AS 손보_초회보험료
                , SUM(손보_월납보험료)       AS 손보_월납보험료
                , SUM(손보_전월건수)         AS 손보_전월건수
                , SUM(손보_전월초회보험료)   AS 손보_전월초회보험료
                , SUM(손보_연금)             AS 손보_연금
                , SUM(손보_연금보험료)       AS 손보_연금보험료
                , SUM(손보_저축)             AS 손보_저축
                , SUM(손보_저축보험료)       AS 손보_저축보험료
                , SUM(손보_보장)             AS 손보_보장
                , SUM(손보_보장보험료)       AS 손보_보장보험료
                , SUM(손보_재물)             AS 손보_재물
                , SUM(손보_재물보험료)       AS 손보_재물보험료
                , SUM(손보_기타)             AS 손보_기타
                , SUM(손보_기타보험료)       AS 손보_기타보험료
                -- 자동차 ************************************************
                , SUM(자동차_건수)           AS 자동차_건수
                , SUM(자동차_원수보험료)     AS 자동차_원수보험료
                , SUM(자동차_전월건수)       AS 자동차_전월건수
                , SUM(자동차_전월원수보험료) AS 자동차_전월원수보험료
                , SUM(일반_건수)             AS 일반_건수
                , SUM(일반_원수보험료)       AS 일반_원수보험료
                , SUM(일반_전월건수)         AS 일반_전월건수
                , SUM(일반_전월원수보험료)   AS 일반_전월원수보험료
        FROM	#TMP_사원별합계 
        WHERE   (지점코드 <> '' )
        GROUP BY 사업단코드, 본부코드, 지점코드,사업단명,  본부명, 지점명 
    END -- End of if : 4
	
	-- 4-1. 본부 합계금액 조회
	IF (@점포레벨 <= 2)
    BEGIN
        INSERT INTO #TMP_사원조직별합계
	    SELECT 사업단코드
                , 본부코드
                , '' 지점코드
                , '' 센터코드
                , '' 팀코드
	            , 사업단명
                , 본부명
                , '' AS 지점명
                , '' AS 센터명
                , '' AS 팀명
                , '' AS 사원코드
                , '' AS 사원명
                , '' AS 재직구분
                , 0 AS 당월재적
                , 0 AS 가동율
                , 0 AS 순서
                , 2 AS 순서4
                , 2 AS 조직레벨
                , 본부코드 AS 점포코드
			    , SUM(당월가동) AS 당월가동
                , SUM(전월가동) AS 전월가동
                -- 생보 **************************************************
                , SUM(생보_건수)             AS 생보_건수
                , SUM(생보_월납화보험료)     AS 생보_월납화보험료
                , SUM(생보_초회보험료)       AS 생보_초회보험료
                , SUM(생보_월납보험료)       AS 생보_월납보험료
                , SUM(생보_전월건수)         AS 생보_전월건수
                , SUM(생보_전월초회보험료)   AS 생보_전월초회보험료
                , SUM(생보_연금)             AS 생보_연금
                , SUM(생보_연금보험료)       AS 생보_연금보험료
                , SUM(생보_저축)             AS 생보_저축
                , SUM(생보_저축보험료)       AS 생보_저축보험료
                , SUM(생보_보장)             AS 생보_보장
                , SUM(생보_보장보험료)       AS 생보_보장보험료
                , SUM(생보_종신)             AS 생보_종신
                , SUM(생보_종신보험료)       AS 생보_종신보험료
                , SUM(생보_변액)             AS 생보_변액
                , SUM(생보_변액보험료)       AS 생보_변액보험료
                , SUM(생보_경영인정기)       AS 생보_경영인정기
                , SUM(생보_경영인정기보험료) AS 생보_경영인정기보험료
                , SUM(생보_기타)             AS 생보_기타
                , SUM(생보_기타보험료)       AS 생보_기타보험료

                , SUM(생보_변액종신)         AS 생보_변액종신
                , SUM(생보_변액종신보험료)   AS 생보_변액종신보험료
                , SUM(생보_VA)               AS 생보_VA
                , SUM(생보_VA보험료)         AS 생보_VA보험료
                , SUM(생보_VUL)              AS 생보_VUL
                , SUM(생보_VUL보험료)        AS 생보_VUL보험료
                , SUM(생보_CI)               AS 생보_CI
                , SUM(생보_CI보험료)         AS 생보_CI보험료
                , SUM(생보_정기)             AS 생보_정기
                , SUM(생보_정기보험료)       AS 생보_정기보험료
                , SUM(생보_연금저축)         AS 생보_연금저축
                , SUM(생보_연금저축보험료)   AS 생보_연금저축보험료
                -- 손보 **************************************************
                , SUM(손보_건수)             AS 손보_건수
                , SUM(손보_월납화보험료)     AS 손보_월납화보험료
                , SUM(손보_초회보험료)       AS 손보_초회보험료
                , SUM(손보_월납보험료)       AS 손보_월납보험료
                , SUM(손보_전월건수)         AS 손보_전월건수
                , SUM(손보_전월초회보험료)   AS 손보_전월초회보험료
                , SUM(손보_연금)             AS 손보_연금
                , SUM(손보_연금보험료)       AS 손보_연금보험료
                , SUM(손보_저축)             AS 손보_저축
                , SUM(손보_저축보험료)       AS 손보_저축보험료
                , SUM(손보_보장)             AS 손보_보장
                , SUM(손보_보장보험료)       AS 손보_보장보험료
                , SUM(손보_재물)             AS 손보_재물
                , SUM(손보_재물보험료)       AS 손보_재물보험료
                , SUM(손보_기타)             AS 손보_기타
                , SUM(손보_기타보험료)       AS 손보_기타보험료
                -- 자동차 ************************************************
                , SUM(자동차_건수)           AS 자동차_건수
                , SUM(자동차_원수보험료)     AS 자동차_원수보험료
                , SUM(자동차_전월건수)       AS 자동차_전월건수
                , SUM(자동차_전월원수보험료) AS 자동차_전월원수보험료
                , SUM(일반_건수)             AS 일반_건수
                , SUM(일반_원수보험료)       AS 일반_원수보험료
                , SUM(일반_전월건수)         AS 일반_전월건수
                , SUM(일반_전월원수보험료)   AS 일반_전월원수보험료
	    FROM	#TMP_사원별합계 
	    WHERE   본부코드 <> ''
	    GROUP BY 사업단코드,본부코드,사업단명,  본부명 
    END -- End of if : 2
	
	-- 5-1. 사업단 합계금액 조회
	IF (@점포레벨 <= 1)
    BEGIN
        INSERT INTO #TMP_사원조직별합계
	    SELECT  사업단코드
                , '' AS 본부코드
                , '' AS 지점코드
                , '' AS 센터코드
                , '' AS 팀코드
	            , 사업단명
                , '' AS 본부명
                , '' AS 지점명
                , '' AS 센터명
                , '' AS 팀명
                , '' AS 사원코드
                , '' AS 사원명
                , '' AS 재직구분
                , 0 AS 당월재적
                , 0 AS 가동율
                , 0 AS 순서
                , 1 AS 순서4
                , 1 AS 조직레벨
                , 사업단코드 AS 점포코드
			    , SUM(당월가동) AS 당월가동
                , SUM(전월가동) AS 전월가동
                -- 생보 **************************************************
                , SUM(생보_건수)             AS 생보_건수
                , SUM(생보_월납화보험료)     AS 생보_월납화보험료
                , SUM(생보_초회보험료)       AS 생보_초회보험료
                , SUM(생보_월납보험료)       AS 생보_월납보험료
                , SUM(생보_전월건수)         AS 생보_전월건수
                , SUM(생보_전월초회보험료)   AS 생보_전월초회보험료
                , SUM(생보_연금)             AS 생보_연금
                , SUM(생보_연금보험료)       AS 생보_연금보험료
                , SUM(생보_저축)             AS 생보_저축
                , SUM(생보_저축보험료)       AS 생보_저축보험료
                , SUM(생보_보장)             AS 생보_보장
                , SUM(생보_보장보험료)       AS 생보_보장보험료
                , SUM(생보_종신)             AS 생보_종신
                , SUM(생보_종신보험료)       AS 생보_종신보험료
                , SUM(생보_변액)             AS 생보_변액
                , SUM(생보_변액보험료)       AS 생보_변액보험료
                , SUM(생보_경영인정기)       AS 생보_경영인정기
                , SUM(생보_경영인정기보험료) AS 생보_경영인정기보험료
                , SUM(생보_기타)             AS 생보_기타
                , SUM(생보_기타보험료)       AS 생보_기타보험료

                , SUM(생보_변액종신)         AS 생보_변액종신
                , SUM(생보_변액종신보험료)   AS 생보_변액종신보험료
                , SUM(생보_VA)               AS 생보_VA
                , SUM(생보_VA보험료)         AS 생보_VA보험료
                , SUM(생보_VUL)              AS 생보_VUL
                , SUM(생보_VUL보험료)        AS 생보_VUL보험료
                , SUM(생보_CI)               AS 생보_CI
                , SUM(생보_CI보험료)         AS 생보_CI보험료
                , SUM(생보_정기)             AS 생보_정기
                , SUM(생보_정기보험료)       AS 생보_정기보험료
                , SUM(생보_연금저축)         AS 생보_연금저축
                , SUM(생보_연금저축보험료)   AS 생보_연금저축보험료
                -- 손보 **************************************************
                , SUM(손보_건수)             AS 손보_건수
                , SUM(손보_월납화보험료)     AS 손보_월납화보험료
                , SUM(손보_초회보험료)       AS 손보_초회보험료
                , SUM(손보_월납보험료)       AS 손보_월납보험료
                , SUM(손보_전월건수)         AS 손보_전월건수
                , SUM(손보_전월초회보험료)   AS 손보_전월초회보험료
                , SUM(손보_연금)             AS 손보_연금
                , SUM(손보_연금보험료)       AS 손보_연금보험료
                , SUM(손보_저축)             AS 손보_저축
                , SUM(손보_저축보험료)       AS 손보_저축보험료
                , SUM(손보_보장)             AS 손보_보장
                , SUM(손보_보장보험료)       AS 손보_보장보험료
                , SUM(손보_재물)             AS 손보_재물
                , SUM(손보_재물보험료)       AS 손보_재물보험료
                , SUM(손보_기타)             AS 손보_기타
                , SUM(손보_기타보험료)       AS 손보_기타보험료
                -- 자동차 ************************************************
                , SUM(자동차_건수)           AS 자동차_건수
                , SUM(자동차_원수보험료)     AS 자동차_원수보험료
                , SUM(자동차_전월건수)       AS 자동차_전월건수
                , SUM(자동차_전월원수보험료) AS 자동차_전월원수보험료
                , SUM(일반_건수)             AS 일반_건수
                , SUM(일반_원수보험료)       AS 일반_원수보험료
                , SUM(일반_전월건수)         AS 일반_전월건수
                , SUM(일반_전월원수보험료)   AS 일반_전월원수보험료
	    FROM	#TMP_사원별합계 
	    WHERE   사업단코드 <> ''
	    GROUP BY 사업단코드,사업단명 
    END -- End of if : 1

	
    -- ******************************************************************************
    -- 재적인원구하기  --------------------------------------------------------------
    -- ******************************************************************************
    -- 0. 회사전체...
    -- SELECT A.점포코드, B.재직인원
    UPDATE  A 
    SET     당월재적 = (SELECT  COUNT(*) 
                        FROM    F_재적기준('0000000000', LEFT(@종료일자, 6)) 
                        WHERE   집계대상 = 'Y' 
                        AND     재적대상여부 ='Y')
    FROM	#TMP_사원조직별합계 AS A
    WHERE   점포코드 = '0000000000'

    /*
    SELECT  B.사업단, COUNT(*) 재적
    FROM    F_재적기준('0000000000',LEFT('20210630',6)) AS A
    INNER JOIN 
            점포마스터V B (NOLOCK)
    ON      A.직상점포코드= B.점포코드 
    WHERE   집계대상 = 'Y'  
    AND     재적대상여부 ='Y'
    GROUP BY B.사업단

    SELECT  B.본부 , COUNT(*) 재적
    FROM    F_재적기준('0000000000',LEFT('20210630',6)) AS A
    INNER JOIN 
            점포마스터V AS B (NOLOCK) 
    ON      A.직상점포코드= B.점포코드 
    WHERE   집계대상 = 'Y'
    AND     재적대상여부 ='Y'
    GROUP BY B.본부
    */

    -- 1. 사업단.
    -- SELECT A.점포코드, B.재직인원
    UPDATE  A 
    SET     당월재적 = 재직인원 
    FROM	#TMP_사원조직별합계 AS A
    INNER JOIN 
            (  
                SELECT  B.사업단 AS 점포코드, COUNT(*) AS 재직인원
                FROM    F_재적기준('0000000000', LEFT(@종료일자, 6)) AS A
                INNER JOIN 
                        점포마스터V AS B (NOLOCK)
                ON      A.직상점포코드= B.점포코드 
                WHERE   집계대상 = 'Y'
                AND     재적대상여부 ='Y'
                GROUP BY B.사업단 
            ) AS B 
    ON      A.점포코드 = B.점포코드 
    WHERE   점포레벨 = 1

    -- 2. 본부.
    -- SELECT A.점포코드, B.재직인원
    UPDATE  A 
    SET     당월재적 = 재직인원 
    FROM	#TMP_사원조직별합계 AS A
    INNER JOIN 
            ( 
                SELECT  B.본부 AS 점포코드
                        , COUNT(*) AS 재직인원
                FROM    F_재적기준('0000000000', LEFT(@종료일자, 6)) AS A
                INNER JOIN 
                        점포마스터V AS B (NOLOCK)
                ON      A.직상점포코드= B.점포코드 
                WHERE  집계대상 = 'Y'
                AND     재적대상여부 ='Y'
                GROUP BY B.본부 
            ) AS B 
    ON      A.점포코드 = B.점포코드 
    WHERE   점포레벨 = 2

    -- 3. 지점.
    -- SELECT A.점포코드, B.재직인원
    UPDATE  A
    SET     당월재적 = 재직인원 
    FROM	#TMP_사원조직별합계 AS A
    INNER JOIN 
            ( 
                SELECT  B.지점 AS 점포코드, COUNT(*) AS 재직인원
                FROM    F_재적기준('0000000000', LEFT(@종료일자, 6)) AS A
                INNER JOIN 
                        점포마스터V AS B (NOLOCK)
                ON      A.직상점포코드= B.점포코드 
                WHERE   집계대상 = 'Y'
                AND     재적대상여부 ='Y'
                GROUP BY B.지점 
            ) AS B 
    ON A.점포코드 = B.점포코드 
    WHERE   점포레벨 = 4

    -- 4. 센터..
    -- SELECT A.점포코드, B.재직인원
    UPDATE  A
    SET     당월재적 = 재직인원 
    FROM	#TMP_사원조직별합계 AS A
    INNER JOIN 
            (
                SELECT  B.센터 AS 점포코드, COUNT(*) AS 재직인원
                FROM    F_재적기준('0000000000', LEFT(@종료일자, 6)) AS A
                INNER JOIN 
                        점포마스터V AS B (NOLOCK)
                ON      A.직상점포코드= B.점포코드 
                WHERE   집계대상 = 'Y'
                AND     재적대상여부 ='Y'
                GROUP BY B.센터 
            ) AS B
    ON      A.점포코드 = B.점포코드 
    WHERE   점포레벨 = 5

    -- 5. 팀..
    -- SELECT A.점포코드, B.재직인원
    UPDATE  A 
    SET     당월재적 = 재직인원 
    FROM	#TMP_사원조직별합계 AS A 
    INNER JOIN 
            ( 
                SELECT  B.팀 AS 점포코드, COUNT(*) AS 재직인원
                FROM    F_재적기준('0000000000', LEFT(@종료일자, 6)) AS A
                INNER JOIN
                        점포마스터V AS B (NOLOCK)
                ON      A.직상점포코드= B.점포코드
                WHERE   집계대상 = 'Y'
                AND     재적대상여부 ='Y'
                GROUP BY B.팀 
            ) AS B
    ON      A.점포코드 = B.점포코드 
    WHERE   점포레벨 = 6
    -- ******************************************************************************
    -- 재적인원구하기 종료
    -- ******************************************************************************

	
    -- ******************************************************************************
    -- 가동율 구하기.
    -- ******************************************************************************
    UPDATE	A
    SET		가동율 = CASE WHEN 당월가동 > 0 AND 당월재적 > 0 THEN (당월가동 / 당월재적) * 100 ELSE 0 END
    --인당생산성 = (월초_보험료 / 당월재적) 
    FROM	#TMP_사원조직별합계 AS A
    /*	
    UPDATE	A
    SET	    가동율 = CASE WHEN 당월가동 > 0 AND 당월재적 > 0 THEN (당월가동 / 당월재적) * 100 ELSE 0 END 
    -- 인당생산성 = (월초_보험료 / 당월재적) 
    FROM	#TMP_사원별합계 AS A
    */
    -- ******************************************************************************
    -- 가동율 구하기 종료
    -- ******************************************************************************
		  

    -- ******************************************************************************
    -- 팀명 설정
    -- ******************************************************************************
    UPDATE  A 
    SET     센터명 = 팀명
            , 팀명 = ''
            , 점포레벨 = 5
    FROM    #TMP_사원조직별합계 AS A
    WHERE   팀코드 <> '' 
    AND     센터코드 = ''
	
    UPDATE  A
    SET     센터명 = 팀명
            , 팀명 = ''
            , 점포레벨 = 5
    FROM    #TMP_사원별합계 AS A
    WHERE   팀코드 <> '' 
    AND     센터코드 = ''
    -- ******************************************************************************
    -- 팀명 설정 종료
    -- ******************************************************************************

	
    -- ******************************************************************************
    -- 순서셋팅 
    -- ******************************************************************************
    UPDATE  A
    SET     순서 = B.순서3
            , 사원코드 = ''
    FROM    #TMP_사원조직별합계 AS A 
    INNER JOIN 
            점포마스터 B (NOLOCK)
    ON      A.점포코드 = B.점포코드 
 
    -- 순서셋팅 
    UPDATE  A 
    SET     순서  = B.순서3
    FROM    #TMP_사원별합계 AS A 
    INNER JOIN 
            점포마스터 AS B (NOLOCK)
    ON      A.점포코드 = B.점포코드 
    -- ******************************************************************************
    -- 순서셋팅 종료
    -- ******************************************************************************
    -- ******************************************************************************
	-- 최종 결과 조회 (기존 항목 유지 + 보험사별 동적 컬럼 추가)
	-- ******************************************************************************
	DECLARE @SQL NVARCHAR(MAX) = '';
	DECLARE @COL_LIST NVARCHAR(MAX) = '';
	DECLARE @V_보험사코드 NVARCHAR(20);
	DECLARE @V_보험사명 NVARCHAR(50);

	-- 1. 보험사 리스트 커서 작업 (위와 동일)
	DECLARE CUR_INS CURSOR FOR 
		SELECT DISTINCT 보험사코드, 보험사명 FROM #TMP_보험사 WHERE 보험사코드 <> '';

	OPEN CUR_INS;
	FETCH NEXT FROM CUR_INS INTO @V_보험사코드, @V_보험사명;

	WHILE @@FETCH_STATUS = 0
    BEGIN
        -- 보험사명에서 특수문자 및 공백 제거 (컬럼명 안전화)
        DECLARE @CleanName NVARCHAR(50) = REPLACE(REPLACE(REPLACE(REPLACE(@V_보험사명, ' ', '_'), '(', ''), ')', ''), '/', '_');

        -- 쉼표로 컬럼 구분 시작
        SET @COL_LIST = @COL_LIST + ', ' + CHAR(13) + CHAR(10); 

        -- 1. 생보사 (ISR1으로 시작하는 경우)
        IF (@V_보험사코드 LIKE 'ISR1%')
        BEGIN
            SET @COL_LIST = @COL_LIST + '
                SUM(CASE WHEN B.보험사코드 = ''' + @V_보험사코드 + ''' AND B.보험사구분 IN (''L'',''생보'') AND B.보종상세 IN (''보장'', ''CI'', ''정기'') THEN B.초회보험료 ELSE 0 END) AS [' + @CleanName + '_생보_1],
                SUM(CASE WHEN B.보험사코드 = ''' + @V_보험사코드 + ''' AND B.보험사구분 IN (''L'',''생보'') AND B.보종상세 = ''종신'' THEN B.초회보험료 ELSE 0 END) AS [' + @CleanName + '_생보_2],
                SUM(CASE WHEN B.보험사코드 = ''' + @V_보험사코드 + ''' AND B.보험사구분 IN (''L'',''생보'') AND B.보종상세 IN (''변액'',''VUL'', ''VA'', ''변액연금'', ''변액종신'') THEN B.초회보험료 ELSE 0 END) AS [' + @CleanName + '_생보_3],
                SUM(CASE WHEN B.보험사코드 = ''' + @V_보험사코드 + ''' AND B.보험사구분 IN (''L'',''생보'') AND B.보종상세 = ''경영인정기'' THEN B.초회보험료 ELSE 0 END) AS [' + @CleanName + '_생보_4],
                SUM(CASE WHEN B.보험사코드 = ''' + @V_보험사코드 + ''' AND B.보험사구분 IN (''L'',''생보'') AND B.보종상세 = ''VA'' THEN B.초회보험료 ELSE 0 END) AS [' + @CleanName + '_생보_5],
                SUM(CASE WHEN B.보험사코드 = ''' + @V_보험사코드 + ''' AND B.보험사구분 IN (''L'',''생보'') AND B.보종상세 = ''VUL'' THEN B.초회보험료 ELSE 0 END) AS [' + @CleanName + '_생보_6],
                SUM(CASE WHEN B.보험사코드 = ''' + @V_보험사코드 + ''' AND B.보험사구분 IN (''L'',''생보'') AND B.보종상세 = ''CI'' THEN B.초회보험료 ELSE 0 END) AS [' + @CleanName + '_생보_7],
                SUM(CASE WHEN B.보험사코드 = ''' + @V_보험사코드 + ''' AND B.보험사구분 IN (''L'',''생보'') AND B.보종상세 = ''정기'' THEN B.초회보험료 ELSE 0 END) AS [' + @CleanName + '_생보_8],
                SUM(CASE WHEN B.보험사코드 = ''' + @V_보험사코드 + ''' AND B.보험사구분 IN (''L'',''생보'') AND B.보종상세 = ''연금저축'' THEN B.초회보험료 ELSE 0 END) AS [' + @CleanName + '_생보_9],
                SUM(CASE WHEN B.보험사코드 = ''' + @V_보험사코드 + ''' AND B.보험사구분 IN (''L'',''생보'') AND B.보종상세 IN (''연금'', ''연금저축'') THEN B.초회보험료 ELSE 0 END) AS [' + @CleanName + '_10]';
        END
        -- 2. 손보사 (ISR2로 시작하는 경우)
        ELSE IF (@V_보험사코드 LIKE 'ISR2%')
        BEGIN
            SET @COL_LIST = @COL_LIST + '
                SUM(CASE WHEN B.보험사코드 = ''' + @V_보험사코드 + ''' AND B.보험사구분 IN (''N'',''손보'') AND B.계약구분 NOT IN (''자동차'',''일반'') THEN CAST(1 AS INT) ELSE 0 END) AS [' + @CleanName + '_손보_1],
                SUM(CASE WHEN B.보험사코드 = ''' + @V_보험사코드 + ''' AND B.보험사구분 IN (''N'',''손보'') AND B.계약구분 NOT IN (''자동차'',''일반'') THEN B.초회보험료 ELSE 0 END) AS [' + @CleanName + '_손보_2],
                SUM(CASE WHEN B.보험사코드 = ''' + @V_보험사코드 + ''' AND B.보험사구분 IN (''N'',''손보'') AND B.보종상세 IN (''연금'',''연금성'') THEN CAST(1 AS INT) ELSE 0 END) AS [' + @CleanName + '_손보_3],
                SUM(CASE WHEN B.보험사코드 = ''' + @V_보험사코드 + ''' AND B.보험사구분 IN (''N'',''손보'') AND B.보종상세 IN (''연금'',''연금성'') THEN B.초회보험료 ELSE 0 END) AS [' + @CleanName + '_손보_4],
                SUM(CASE WHEN B.보험사코드 = ''' + @V_보험사코드 + ''' AND B.보험사구분 IN (''N'',''손보'') AND B.보종상세 IN (''재물'',''재물성'') THEN CAST(1 AS INT) ELSE 0 END) AS [' + @CleanName + '_손보_5],
                SUM(CASE WHEN B.보험사코드 = ''' + @V_보험사코드 + ''' AND B.보험사구분 IN (''N'',''손보'') AND B.보종상세 IN (''재물'',''재물성'') THEN B.초회보험료 ELSE 0 END) AS [' + @CleanName + '_손보_6],
                SUM(CASE WHEN B.보험사코드 = ''' + @V_보험사코드 + ''' AND B.계약구분 = ''자동차'' THEN CAST(1 AS INT) ELSE 0 END) AS [' + @CleanName + '_자동차_1],
                SUM(CASE WHEN B.보험사코드 = ''' + @V_보험사코드 + ''' AND B.계약구분 = ''자동차'' THEN B.초회보험료 ELSE 0 END) AS [' + @CleanName + '_자동차_2],
                SUM(CASE WHEN B.보험사코드 = ''' + @V_보험사코드 + ''' AND B.계약구분 = ''일반'' THEN CAST(1 AS INT) ELSE 0 END) AS [' + @CleanName + '_일반_1],
                SUM(CASE WHEN B.보험사코드 = ''' + @V_보험사코드 + ''' AND B.계약구분 = ''일반'' THEN B.초회보험료 ELSE 0 END) AS [' + @CleanName + '_일반_2]';
        END

        FETCH NEXT FROM CUR_INS INTO @V_보험사코드, @V_보험사명;
    END
	CLOSE CUR_INS; DEALLOCATE CUR_INS;

	-- 2. 최종 쿼리 (A 테이블의 기존 항목들은 MAX로, B 테이블 상세는 SUM으로)
	SET @SQL = '
	SELECT 
		  A.사업단코드
		, MAX(A.사업단명) AS 사업단명
		, MAX(A.당월재적) AS 당월재적
		, MAX(A.당월가동) AS 당월가동
		, MAX(A.가동율)   AS 가동율

		-- [기존 전체 항목 유지]
		, MAX(A.생보_건수)           AS 생보_건수
		, MAX(A.생보_월납화보험료)   AS 생보_월납화보험료
		, MAX(A.생보_초회보험료)     AS 생보_초회보험료
		, MAX(A.생보_월납보험료)     AS 생보_월납보험료
		, MAX(A.생보_전월건수)       AS 생보_전월건수
		, MAX(A.생보_전월초회보험료) AS 생보_전월초회보험료
		, MAX(A.생보_연금)           AS 생보_연금
		, MAX(A.생보_연금보험료)     AS 생보_연금보험료
		, MAX(A.생보_저축)           AS 생보_저축
		, MAX(A.생보_저축보험료)     AS 생보_저축보험료
		, MAX(A.생보_보장)           AS 생보_보장
		, MAX(A.생보_보장보험료)     AS 생보_보장보험료
		, MAX(A.생보_종신)           AS 생보_종신
		, MAX(A.생보_종신보험료)     AS 생보_종신보험료
		, MAX(A.생보_변액)           AS 생보_변액
		, MAX(A.생보_변액보험료)     AS 생보_변액보험료
		, MAX(A.생보_경영인정기)     AS 생보_경영인정기
		, MAX(A.생보_경영인정기보험료) AS 생보_경영인정기보험료
		, MAX(A.생보_기타)           AS 생보_기타
		, MAX(A.생보_기타보험료)     AS 생보_기타보험료
        , MAX(A.생보_변액종신)       AS 생보_변액종신
        , MAX(A.생보_VA)             AS 생보_VA
        , MAX(A.생보_VUL)            AS 생보_VUL
        , MAX(A.생보_CI)             AS 생보_CI
        , MAX(A.생보_정기)           AS 생보_정기
        , MAX(A.생보_연금저축)       AS 생보_연금저축

		, MAX(A.손보_건수)           AS 손보_건수
		, MAX(A.손보_초회보험료)     AS 손보_초회보험료
		, MAX(A.자동차_건수)         AS 자동차_건수
		, MAX(A.자동차_원수보험료)   AS 자동차_원수보험료

		-- [동적 보험사별 항목 추가]
		' + ISNULL(@COL_LIST, '') + '

		, ''1'' AS SUP_사업단, ''1'' AS SUP_본부, ''1'' AS SUP_지점, ''1'' AS SUP_센터, ''1'' AS SUP_팀
	FROM #TMP_사원조직별합계 A
	LEFT JOIN #TMP_실적 B ON A.사업단코드 = B.사업단코드 AND B.구분 = ''당월''
	WHERE A.순서4 = 1 
	GROUP BY A.사업단코드
	ORDER BY MAX(A.순서)';

	EXEC sp_executesql @SQL;

	-- 임시테이블 삭제
	DROP TABLE #TMP_실적; DROP TABLE #TMP_보험사; DROP TABLE #TMP_사원합계;

	DROP TABLE #TMP_사원별합계;
	DROP TABLE #TMP_사원조직별합계;