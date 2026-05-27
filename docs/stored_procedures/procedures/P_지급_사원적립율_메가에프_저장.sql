

-- 구 vfc -> 신 vfc 이관 2021.03.08 완료
-- =============================================
-- Author:		임준용
-- Create date: 2018.03.09
-- Description:	사원별 적립율 관리
-- EXEC P_지급_사원적립율_메가에프_저장 'F_DATA', '-1', '20210825', '0000000017', '0000000059', '0000000267', '', '', '', '', '50', '50000000', '', 'admin'
-- select * from 지급_사원적립율_메가에프
-- =============================================
CREATE PROCEDURE [dbo].[P_지급_사원적립율_메가에프_저장](
	 @구분			AS VARCHAR(12) = 'I' -- I : 사원으로 등록 / A: 직급으로 저장 / J : 조직 / INSU : 보험사별
    ,@SEQ			AS INT = -1
	,@업적년월		AS VARCHAR(10) = ''
    ,@사업단코드		AS VARCHAR(10) = ''
	,@본부코드		AS VARCHAR(10) = ''
	,@지점코드		AS VARCHAR(10) = ''
	,@센터코드		AS VARCHAR(10) = ''
    ,@사원코드		AS VARCHAR(15) = ''			
	,@시작일자		AS VARCHAR(8)  = ''
    ,@종료일자		AS VARCHAR(8)  = ''
	,@적립율        AS VARCHAR(20)  = ''
    ,@적립금한도액  AS VARCHAR(20)  = ''
	,@비고 			AS VARCHAR(100)= ''  
	,@등록자		AS VARCHAR(15) = ''
--	,@직급코드		AS VARCHAR(20) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE 
        @마감일자       VARCHAR(8)
        ,@n본부코드     VARCHAR(10)
        ,@n지사코드     VARCHAR(10)
        ,@n지점코드     VARCHAR(10)
        ,@n센터코드       VARCHAR(10)
        ,@N적립율       NUMERIC(10,3)
        ,@N적립금한도액 NUMERIC(18,0)
        ,@nMsg          VARCHAR(100) 
        --,@n직급코드 VARCHAR(20)
        
    --마감일자 = 업적년월 말일자
    IF @구분 <> 'D'
    BEGIN
        SELECT @마감일자 = CONVERT(VARCHAR(8), DATEADD(DD,-1,DATEADD(MM,1,LEFT(@업적년월,6)+'01')),112);
    END 

    -- 시작일자 및 종료일자 셋팅
    SET @시작일자 = CASE WHEN ISNULL(@시작일자,'') = '' THEN LEFT(@업적년월, 6) + '01' ELSE @시작일자 END
    SET @종료일자 = CASE WHEN ISNULL(@종료일자,'') = '' THEN @마감일자 ELSE @종료일자 END

    -- 형변환
	BEGIN TRY
        SET @N적립율 = CASE WHEN @적립율 = '' THEN 0 ELSE CONVERT(NUMERIC(10,3),@적립율) END
        SET @N적립금한도액 = CASE WHEN @적립금한도액 = '' THEN 0 ELSE CONVERT(NUMERIC(18,0),@적립금한도액) END
	END TRY
	BEGIN CATCH
	    SET @nMsg  = '해당규정[사원코드:'+@사원코드+']의 적립율,적립한도액이 잘못되었습니다.'
		RAISERROR(@nMsg,16, 1, '', '', '')
		RETURN
	END CATCH


    --2.지급내역 존재여부 확인
	-----------------------------------------------------------------------------------------------------------//시작
	/*
    IF EXISTS(SELECT 'X' FROM 수수료집계_사원 (NOLOCK) WHERE LEFT(지급일자,6) = LEFT(@업적년월,6) AND 본부코드 = @n본부코드)
    BEGIN
        RAISERROR('지급내역이 존재하는 규정은 [수정/삭제]할 수 없습니다.',16, 1, '', '', '')
		RETURN
    END -- END OF IF:수수료집계_사원 체크
	*/
	-----------------------------------------------------------------------------------------------------------//끝

    -- 등록 - 건별
	IF @구분 = 'I'
	BEGIN
		DELETE  A
        FROM    지급_사원적립율_메가에프 AS A
        WHERE   SEQ = @SEQ
        
        INSERT INTO 지급_사원적립율_메가에프(
			본부코드,지사코드,지점코드,센터코드,사원코드
            ,시작일자,종료일자,적립율,적립금한도액,등록자	
        )VALUES(
            @사업단코드,@본부코드,@지점코드,@센터코드,@사원코드
            ,@시작일자 ,@종료일자,@N적립율,@N적립금한도액,@등록자 
        )
	END -- END OF IF : 등록 - 건별

    -- 기초설정
    IF @구분 = 'F_DATA'
    BEGIN
        DELETE	A
        FROM	지급_사원적립율_메가에프 AS A (NOLOCK)
        WHERE	A.시작일자 = LEFT(@업적년월,6)+'01'
        AND     A.본부코드 = @사업단코드
        AND     ISNULL(A.지사코드,'') LIKE @본부코드 + '%'
        AND     ISNULL(A.지점코드,'') LIKE @지점코드 + '%' 
        AND     ISNULL(A.센터코드,'')   LIKE @센터코드 + '%'

        INSERT INTO 지급_사원적립율_메가에프(
			본부코드,지사코드,지점코드,센터코드,사원코드
            ,시작일자,종료일자,적립율,적립금한도액,등록자	
        )
        SELECT	A.본부, A.지사, A.지점, A.팀, A.사원코드
                ,@시작일자 AS 시작일자
                ,@종료일자 AS 종료일자
                ,@N적립율 AS 적립율
                ,@N적립금한도액 AS 적립금한도액
                ,@등록자 AS 등록자
		FROM	사원점포변경이력 AS A (NOLOCK)
		WHERE	A.채널 = @사업단코드
        AND     @마감일자 BETWEEN A.시작년월 AND A.종료년월
        AND     ISNULL(A.본부,'') LIKE @본부코드 + '%'
        AND     ISNULL(A.지사,'') LIKE @지점코드 + '%' 
        AND     ISNULL(A.지점,'')   LIKE @센터코드 + '%'
    END -- END OF IF : 기초설정

    -- 삭제
	IF @구분 = 'D'
	BEGIN
		DELETE  A
        FROM    지급_사원적립율_메가에프 AS A
        WHERE   SEQ = @SEQ
	END -- END OF IF : 삭제

END

