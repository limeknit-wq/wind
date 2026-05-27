-- =============================================
-- Author:      김진영
-- Create date: 2019/03/20
-- Description: 사용인코드 관리 - 등록
-- 0322 -> 업로드 등록일자 추가

-- SELECT * FROM 사원_사용인코드 GROUP BY 일련번호 HAVING COUNT(일련번호) > 1 
-- EXEC P_NewFPCodeUpload_NEW사용인코드_저장 '41248'>
-- =============================================
CREATE PROCEDURE [dbo].[P_NewFPCodeUpload_NEW사용인코드_저장]
	@구분				VARCHAR(10) = '' -- I:등록,U:수정,D:삭제
	,@일련번호			BIGINT
	,@사원코드			VARCHAR(10) = ''
	,@사용인코드		VARCHAR(10) = ''
    ,@보험사코드		VARCHAR(10) = ''
	,@시작일자			VARCHAR(10) = ''
    ,@종료일자			VARCHAR(10) = ''
	,@위촉일자			VARCHAR(10) =''
	,@해촉일자			VARCHAR(10) =''
    ,@손보협회등록일	VARCHAR(10) = ''
    ,@손보제3등록일		VARCHAR(10) = ''
	,@대표코드여부		VARCHAR(1)=''
    ,@비고				VARCHAR(300) = ''
    ,@등록수정사번		VARCHAR(10) = ''
	,@등록수정일자		VARCHAR(12) = ''
AS
BEGIN
	SET NOCOUNT ON;
	 
    set @시작일자 = replace(replace(@시작일자,'-',''),'.','')
	set @종료일자 = replace(replace(@종료일자,'-',''),'.','')
	set @위촉일자 = replace(replace(@위촉일자,'-',''),'.','')
	set @해촉일자 = replace(replace(@해촉일자,'-',''),'.','')
	set @손보협회등록일 = replace(replace(@손보협회등록일,'-',''),'.','')
	set @손보제3등록일  = replace(replace(@손보제3등록일,'-',''),'.','')

	if isnull(@종료일자,'') = ''
	   set @종료일자 = '99991231'

    if isnull(@해촉일자,'') = ''
	   set @해촉일자 = '99991231'

    if @보험사코드 = 'ISR108' -- 삼성생명이면 '000' 제외...등록시는 제외, 조회시는 추가..
	   set @사용인코드 = convert(varchar(20), convert(int, @사용인코드))

	IF @구분 = 'IU'
		BEGIN
		IF NOT EXISTS	(
						SELECT	1
						FROM	사원_사용인코드
						WHERE	일련번호 = @일련번호
					)
			
		INSERT INTO	사원_사용인코드( 
					사원코드
					,보험사코드
					,대표코드여부
					,사용인코드
					,위촉일자
					,해촉일자
					,손보협회등록일
					,손보제3등록일	
	
					, 비고
                    , 업로드_등록일자
					, 등록사원코드
					, 등록일자
					, 수정사원코드
					, 수정일자
					) 
			
				VALUES ( 		
						@사원코드		
						, @보험사코드
						, @대표코드여부
						, ISNULL(@사용인코드,'')
						, @위촉일자
						, @해촉일자
						, @손보협회등록일
						, @손보제3등록일	

						, @비고
						, convert(varchar(8),getdate(),112)
						, @등록수정사번
						, GETDATE()
						, @등록수정사번
						, GETDATE()
						)
				
		ELSE
			UPDATE	사원_사용인코드

			SET		사원코드			= @사원코드
			,		보험사코드			= @보험사코드
			,		대표코드여부		= @대표코드여부
			,		사용인코드			= @사용인코드
			,		위촉일자			= @위촉일자
			,		해촉일자			= @해촉일자
			,		손보제3등록일		= @손보제3등록일
			,		손보협회등록일		= @손보협회등록일

			,		비고				= @비고
			,       업로드_등록일자     = convert(varchar(8),getdate(),112)
			,		수정사원코드		= @등록수정사번
			,		수정일자			= GETDATE()
			
			WHERE	일련번호			= @일련번호
	END

	IF @구분 = 'D'
	BEGIN
		DELETE FROM 사원_사용인코드
		WHERE		일련번호			= @일련번호
	END
END
