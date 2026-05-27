

-- 구 vfc -> 신 vfc 이관 2021.03.08 완료
-- =============================================
-- Author:		정경윤
-- Create date: 2018.01.30
-- Description:	사원지급율등록(표준) TARGET TABLE 지급_유지규정_사원율_메가에프

-- exec P_지급_유지규정_표준_사원저장_시점별  'D' ,'1697','' ,'' ,'' ,'' ,'' ,'' ,'' ,'' ,'' ,'' ,'' ,'' ,'' ,''
-- exec P_지급_유지규정_표준_사원저장_시점별 'AllD' ,'','20180201','00226','00581','','','','','','','','','','',''

-- select * from 지급_유지규정_사원율_메가에프

-- EXEC P_지급_유지규정_표준_사원저장_시점별_메가에프 'AllD','','202101','0000000017','0000000059','0000000267' ,''
-- EXEC P_지급_유지규정_표준_사원저장_시점별_메가에프 'I','','202101','0000000003','0000000994','0000001167' ,'', 'M213653'
-- =============================================
CREATE PROCEDURE [dbo].[P_지급_유지규정_표준_사원저장_시점별_메가에프] (
	 @구분			AS VARCHAR(12) = 'I' -- I : 사원으로 등록 / A: 직급으로 저장 / J : 조직 / INSU : 보험사별 / 'AllD' : 규정전체삭제
    ,@SEQ			AS INT = -1
	,@업적년월		AS VARCHAR(10) = ''
    ,@사업단코드		AS VARCHAR(10) = ''
	,@본부코드		AS VARCHAR(10) = ''
	,@지점코드		AS VARCHAR(10) = ''
	,@센터코드		AS VARCHAR(10) = ''
    ,@사원코드		AS VARCHAR(15) = ''
	,@시작일자		AS VARCHAR(8)  = ''
    ,@종료일자		AS VARCHAR(8)  = ''
	,@생보지급율	AS VARCHAR(20) = ''
	,@손보지급율	AS VARCHAR(20) = ''
	,@일반지급율	AS VARCHAR(20) = ''
	,@자동차지급율	AS VARCHAR(20) = ''
	,@해촉지급율	AS VARCHAR(20) = ''

	,@유지가감율	        AS VARCHAR(20) = ''
	,@해촉시지급관리자코드	AS VARCHAR(20) = ''
	,@해촉시관리자반영여부	AS VARCHAR(1) = ''
	,@해촉자산출여부        AS VARCHAR(1) = ''

	,@비고 			AS VARCHAR(100)= ''  
	,@등록자		AS VARCHAR(15) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE 
		 @n사업단코드     VARCHAR(10) = '' 
		,@n본부코드     VARCHAR(10) = '' 
		,@n지점코드     VARCHAR(10) = '' 
		,@n센터코드       VARCHAR(10) = ''
		,@n생보지급율   FLOAT = 0 
		,@n손보지급율	FLOAT = 0 
		,@n일반지급율   FLOAT = 0 
		,@n자동차지급율 FLOAT = 0
		,@n해촉지급율   FLOAT = 0
		,@n유지가감율   FLOAT = 0
		,@nMsg          VARCHAR(200) = ''
		,@마감일자      VARCHAR(8)

	
	SET @해촉자산출여부 = CASE WHEN @해촉자산출여부 = '1' THEN 'Y' ELSE 'N' END

    --마감일자 = 업적년월 말일자
    SELECT @마감일자 = CONVERT(VARCHAR(8), DATEADD(DD,-1,DATEADD(MM,1,LEFT(@업적년월,6)+'01')),112);

    -- 지급내역 존재여부 확인
	-----------------------------------------------------------------------------------------------------------//시작
	/*
    IF EXISTS(SELECT 'X' FROM 수수료집계_사원 (NOLOCK) WHERE LEFT(지급일자,6) = LEFT(@업적년월,6) AND 사업단코드 = @사업단코드)
    BEGIN
        RAISERROR('지급내역이 존재하는 규정은 [수정/삭제]할 수 없습니다.',16, 1, '', '', '')
        RETURN
    END -- END OF IF:수수료집계_사원 체크
	*/
	-----------------------------------------------------------------------------------------------------------//끝

	BEGIN TRY
		IF @생보지급율		= '' SET @n생보지급율		= 0 ELSE SET @n생보지급율		= CONVERT(FLOAT,@생보지급율)	
		IF @손보지급율		= '' SET @n손보지급율		= 0 ELSE SET @n손보지급율		= CONVERT(FLOAT,@손보지급율)	
		IF @일반지급율		= '' SET @n일반지급율		= 0 ELSE SET @n일반지급율		= CONVERT(FLOAT,@일반지급율)	
		IF @자동차지급율	= '' SET @n자동차지급율		= 0 ELSE SET @n자동차지급율		= CONVERT(FLOAT,@자동차지급율)	
		IF @해촉지급율   	= '' SET @n해촉지급율		= 0 ELSE SET @n해촉지급율		= CONVERT(FLOAT,@해촉지급율)
		IF @유지가감율   	= '' SET @n유지가감율		= 0 ELSE SET @n유지가감율		= CONVERT(FLOAT,@유지가감율)
	END TRY
	
	BEGIN CATCH
	    SELECT @nMsg  = '사원지급율등록에 실패 하였습니다.'
		RAISERROR(@nMsg,16, 1, '', '', '')
		RETURN
	END CATCH
	
	-- 시작일자 및 종료일자 셋팅
	IF ISNULL(@시작일자,'') =''
	BEGIN
		SELECT @시작일자 = LEFT(@업적년월, 6) + '01'
	END
	
	IF ISNULL(@종료일자, '') = ''
	BEGIN
		SELECT @종료일자 = @마감일자
	END

	IF @구분 = 'I' -- 특정사원
	BEGIN
		DELETE	A
		FROM	지급_유지규정_사원율_메가에프 AS A 
		WHERE	A.SEQ = @SEQ

		INSERT INTO 지급_유지규정_사원율_메가에프 
		(	
			 본부코드 ,지사코드,지점코드 ,센터코드 ,사원코드	,시작일자,종료일자				
			,생보지급율 ,손보지급율,일반지급율 ,자동차지급율 , 해촉지급율
			,유지가감율, 해촉시지급관리자코드, 해촉시관리자반영여부, 해촉자산출여부
		    ,등록자, 시스템일자
		) VALUES (
			 @사업단코드 ,@본부코드 ,@지점코드 ,@센터코드 ,@사원코드 ,@시작일자 ,@종료일자	
			 ,@n생보지급율 ,@n손보지급율 ,@n일반지급율 ,@n자동차지급율 ,@n해촉지급율
			 ,@n유지가감율, @해촉시지급관리자코드, @해촉시관리자반영여부, @해촉자산출여부
			 ,@등록자 
			 ,GETDATE()
		)

	END -- END OF @구분=I

	IF @구분 IN ('J', 'JaLL')
	BEGIN 
		
		IF @구분 = 'J' -- 조직별
		BEGIN
			UPDATE	A 
			SET		 본부코드		= @사업단코드
					,지사코드		= @본부코드
					,지점코드		= @지점코드
					,센터코드		= @센터코드
					,사원코드		= @사원코드
					,시작일자		= @시작일자
					,종료일자		= @종료일자
					,생보지급율		= @n생보지급율
					,손보지급율		= @n손보지급율					
					,일반지급율  	= @n일반지급율
					,자동차지급율	= @n자동차지급율
					,해촉지급율	    = @n해촉지급율

					,유지가감율	    = @n유지가감율
	                ,해촉시지급관리자코드 = @해촉시지급관리자코드
	                ,해촉시관리자반영여부 = @해촉시관리자반영여부
					,해촉자산출여부 = @해촉자산출여부

					,수정자			= @등록자		
					,수정일자		= GETDATE()	
			FROM	지급_유지규정_사원율_메가에프 AS A (NOLOCK)
			WHERE	SEQ = @SEQ

			IF @@ROWCOUNT = 0 
			INSERT INTO 지급_유지규정_사원율_메가에프 
				(	
					본부코드 ,지사코드	,지점코드 ,센터코드 ,사원코드	 ,시작일자,종료일자				
					,생보지급율 ,손보지급율 ,일반지급율 ,자동차지급율 ,해촉지급율
					,유지가감율, 해촉시지급관리자코드, 해촉시관리자반영여부, 해촉자산출여부
		            ,등록자,시스템일자
				) VALUES (
					@사업단코드 ,@본부코드 ,@지점코드 ,@센터코드 ,@사원코드  ,@시작일자 ,@종료일자		
					,@n생보지급율 ,@n손보지급율 ,@n일반지급율 ,@n자동차지급율 ,@n해촉지급율
					,@n유지가감율, @해촉시지급관리자코드, @해촉시관리자반영여부, @해촉자산출여부
					,@등록자
					,GETDATE()
				)
		END -- END OF IF : J 
		
		IF @구분 = 'JaLL' -- 조직별
		BEGIN	
			DELETE	A
			FROM	지급_유지규정_사원율_메가에프 AS A (NOLOCK)
			WHERE	시작일자 = LEFT(@업적년월,6)+'01'
			AND     본부코드 = @사업단코드
			AND     지사코드 LIKE '%' + @본부코드 + '%'
			AND     지점코드 LIKE '%' + @지점코드 + '%' 
			AND     센터코드 LIKE '%' + @센터코드 + '%'


			INSERT INTO 지급_유지규정_사원율_메가에프 
			(	
				본부코드 ,지사코드	,지점코드 ,센터코드 ,사원코드 ,시작일자 ,종료일자				
				,생보지급율 ,손보지급율 ,일반지급율 ,자동차지급율 ,해촉지급율
                ,유지가감율, 해촉시지급관리자코드, 해촉시관리자반영여부, 해촉자산출여부
		        ,등록자, 시스템일자		
			) 
			SELECT	A.채널, A.본부 ,A.지사 ,A.지점 ,A.사원코드 ,@시작일자 ,@종료일자
					,@n생보지급율 ,@n손보지급율 ,@n일반지급율 ,@n자동차지급율 ,@n해촉지급율
					,@n유지가감율, @해촉시지급관리자코드, @해촉시관리자반영여부, @해촉자산출여부
					,@등록자
					,GETDATE()
			FROM	사원점포변경이력 AS A
			WHERE	A.채널 = @사업단코드
			  AND	@마감일자 BETWEEN A.시작년월 AND A.종료년월
			  AND	본부 LIKE '%' + @본부코드 + '%'
			  AND	지사 LIKE '%' + @지점코드 + '%'
			  AND	지점 LIKE '%' + @센터코드 + '%'

		END --END OF IF:구분 JaLL
	END --END OF IF: 구분 IN ('J', 'JaLL')

	
	IF @구분 IN('D','AllD')
    BEGIN
        IF @구분 = 'D'
		BEGIN
			DELETE A FROM 지급_유지규정_사원율_메가에프 AS A WHERE SEQ = @SEQ
		END
		IF @구분 = 'AllD'
		BEGIN
			DELETE  A 
			FROM	지급_유지규정_사원율_메가에프 AS A 
 			WHERE	A.시작일자 = LEFT(@업적년월,6)+'01'
 			  AND	A.본부코드 = @사업단코드
 			  AND	A.지사코드 LIKE @본부코드 + '%'
 			  AND	A.지점코드 LIKE @지점코드 + '%'
 			  AND	A.센터코드 LIKE @센터코드 + '%'
			
			
		END

-- COALESCE (인자 중에서 처음으로 NULL이 아닌 것을 리턴)
--Searched CASE expression:  

    END -- END OF IF:@구분 IN('D','INSUD')
END


-- SELECT * FROM 지급_유지규정_사원율_메가에프
-- SELECT TOP 5 * FROM 사원마스터 (NOLOCK);
-- SELECT 직상점포 FROM 사원마스터 (NOLOCK) WHERE 사원코드 IN ('M231825','M231912', 'M231913', 'M231939', 'M231947', 'M231948', 'M231955')


