
/************************************************************************
                     사원_예치적립율 저장/삭제

-- 변경이력
-- 작성일자 : 2021.06.16 백성흠
*************************************************************************/
CREATE PROCEDURE [dbo].[P_위험예치적립_저장]
(
     @구분          VARCHAR(1) = '' -- I:등록,D:삭제
    ,@업적년월      VARCHAR(6) = ''
	,@본부코드      VARCHAR(10) = ''
    ,@사원코드      VARCHAR(10) = ''
	,@적립율        VARCHAR(10) = ''
    ,@비고          VARCHAR(200) = ''
    ,@등록자        VARCHAR(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

    DECLARE
        @MSG           VARCHAR(500) = ''	   
       ,@n적립율       DECIMAL(7,3) = 0
       ,@n적립금한도액 NUMERIC(18,0) = 0

    -- 형변환
	IF @구분 = 'I'
    BEGIN
	     BEGIN TRY
             SET @n적립율 = (CASE WHEN @적립율 = '' THEN 0 ELSE CONVERT(DECIMAL(7,3),@적립율) END)
	     END TRY
	     BEGIN CATCH
	          SET @MSG  = '해당규정[사원코드:'+@사원코드+']의 적립율이 잘못되었습니다.'
	     	  RAISERROR(@MSG,16, 1, '', '', '')
	     	  RETURN
	     END CATCH
	END

    --기본값 : 메가리치(0000000003) 설정
    IF @본부코드 IN ('','undefined') SET @본부코드 = '0000000003';  

    IF EXISTS(SELECT 'X' FROM 마감마스터 (NOLOCK) WHERE 마감년월 = @업적년월 AND 본부코드 = @본부코드 AND ISNULL(위험예치적립율마감,'') = 'T')
    BEGIN
        SET @MSG = '해당 업적년월['+@업적년월+']은 이미 마감되었습니다.'
        Raiserror(@MSG,16, 1, '', '', '')
        RETURN
    END

	--삭제시
    IF @구분 = 'D'
    BEGIN
        DELETE A
          FROM 사원_예치적립율 AS A
         WHERE 업적년월 = @업적년월
		   AND 본부코드 = @본부코드
           AND 사원코드 = @사원코드
    END
    ELSE IF @구분 = 'I'  --저장시
    BEGIN
	     --수정
         UPDATE A
            SET 적립율 = @n적립율
			   ,비고 = @비고
               ,수정자 = @등록자
			   ,수정일자 = GETDATE()
          FROM 사원_예치적립율 A
         WHERE 업적년월 = @업적년월
		   AND 본부코드 = @본부코드
           AND 사원코드 = @사원코드

         IF @@ROWCOUNT = 0
         BEGIN
              INSERT INTO 사원_예치적립율
		             (업적년월,본부코드,사원코드,적립율,적립금한도액,신규등록자,비고,등록자,시스템일자)
              VALUES(@업적년월,@본부코드,@사원코드,@n적립율,@n적립금한도액,'Y',@비고,@등록자,GETDATE())
         END
    END
END
