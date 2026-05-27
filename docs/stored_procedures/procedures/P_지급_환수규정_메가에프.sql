
--  구 vfc -> 신 vfc 이관 2021.03.08 완료
CREATE PROCEDURE [dbo].[P_지급_환수규정_메가에프]
     @구분    		CHAR(1) = 'I'
    ,@SEQ           INT = 0
	,@사업단    		VARCHAR(10) =''
	,@본부    		VARCHAR(10) =''
	,@지점    		VARCHAR(10) =''
	,@센터    		VARCHAR(10) =''
	,@보험사코드	VARCHAR(20) ='' 
	,@보험사구분	VARCHAR(6)	=''
	,@상품구분      VARCHAR(10)	=''
	,@직급          VARCHAR(10) =''
	,@시작일자  	VARCHAR(8)	=''
	,@종료일자  	VARCHAR(8) 	=''
	,@지급구분  	VARCHAR(10) =''
	,@환수율1      	VARCHAR(20) = ''
	,@환수율2      	VARCHAR(20) = ''
	,@환수율3      	VARCHAR(20) = ''
	,@환수율4      	VARCHAR(20) = ''
	,@환수율5      	VARCHAR(20) = ''
	,@환수율6      	VARCHAR(20) = ''
	,@환수율7      	VARCHAR(20) = ''
	,@환수율8      	VARCHAR(20) = ''
	,@환수율9      	VARCHAR(20) = ''
	,@환수율10     	VARCHAR(20) = ''
	,@환수율11     	VARCHAR(20) = ''
	,@환수율12     	VARCHAR(20) = ''
	,@환수율13     	VARCHAR(20) = ''
	,@환수율14     	VARCHAR(20) = ''
	,@환수율15     	VARCHAR(20) = ''
	,@환수율16     	VARCHAR(20) = ''
	,@환수율17     	VARCHAR(20) = ''
	,@환수율18     	VARCHAR(20) = ''
	,@환수율19     	VARCHAR(20) = ''
	,@환수율20     	VARCHAR(20) = ''
	,@환수율21     	VARCHAR(20) = ''
	,@환수율22     	VARCHAR(20) = ''
	,@환수율23     	VARCHAR(20) = ''
	,@환수율24     	VARCHAR(20) = ''
	,@환수율25     	VARCHAR(20) = ''
	,@승환율     	VARCHAR(20) = ''
	,@비고          VARCHAR(100) =''
	,@종료구분      VARCHAR(1)  =''
    ,@규정타입적용	VARCHAR(2)	= '' -- Y, ''
    ,@규정타입		VARCHAR(20)	= '' 
	,@등록자	    VARCHAR(15)  =''
  AS
BEGIN
	SET NOCOUNT ON  

	DECLARE
		 @n환수율1	FLOAT = 0
		,@n환수율2	FLOAT = 0
		,@n환수율3	FLOAT = 0
		,@n환수율4	FLOAT = 0
		,@n환수율5	FLOAT = 0
		,@n환수율6	FLOAT = 0
		,@n환수율7	FLOAT = 0
		,@n환수율8	FLOAT = 0
		,@n환수율9	FLOAT = 0
		,@n환수율10	FLOAT = 0
		,@n환수율11	FLOAT = 0
		,@n환수율12	FLOAT = 0
		,@n환수율13	FLOAT = 0
		,@n환수율14	FLOAT = 0
		,@n환수율15	FLOAT = 0
		,@n환수율16	FLOAT = 0
		,@n환수율17	FLOAT = 0
		,@n환수율18	FLOAT = 0
		,@n환수율19	FLOAT = 0
		,@n환수율20	FLOAT = 0
		,@n환수율21	FLOAT = 0
		,@n환수율22	FLOAT = 0
		,@n환수율23	FLOAT = 0
		,@n환수율24	FLOAT = 0
		,@n환수율25	FLOAT = 0
		,@n승환율	FLOAT = 0
		,@nMsg		VARCHAR(200)

  	
	IF @구분 = 'I'
    BEGIN
		SET @규정타입적용 = CASE WHEN @규정타입적용 = 'Y' THEN 'Y' ELSE '' END
		SET @규정타입 = CASE WHEN @규정타입적용 = 'Y' THEN ISNULL(@규정타입,'') ELSE '' END

        IF @규정타입적용 = 'Y' AND @규정타입 = ''
        BEGIN
            SELECT @nMsg  = '환수규정 등록에 실패 하였습니다. - 규정타입미선택'
			RAISERROR(@nMsg,16, 1, '', '', '')
			RETURN
        END -- END OF IF

		BEGIN TRY
            SET @n환수율1  = CONVERT(FLOAT,@환수율1)
			SET @n환수율2  = CONVERT(FLOAT,@환수율2)
			SET @n환수율3  = CONVERT(FLOAT,@환수율3)
			SET @n환수율4  = CONVERT(FLOAT,@환수율4)
			SET @n환수율5  = CONVERT(FLOAT,@환수율5)
			SET @n환수율6  = CONVERT(FLOAT,@환수율6)
			SET @n환수율7  = CONVERT(FLOAT,@환수율7)
			SET @n환수율8  = CONVERT(FLOAT,@환수율8)
			SET @n환수율9  = CONVERT(FLOAT,@환수율9)
			SET @n환수율10 = CONVERT(FLOAT,@환수율10)
			SET @n환수율11 = CONVERT(FLOAT,@환수율11)
			SET @n환수율12 = CONVERT(FLOAT,@환수율12)
			SET @n환수율13 = CONVERT(FLOAT,@환수율13)
			SET @n환수율14 = CONVERT(FLOAT,@환수율14)
			SET @n환수율15 = CONVERT(FLOAT,@환수율15)
			SET @n환수율16 = CONVERT(FLOAT,@환수율16)
			SET @n환수율17 = CONVERT(FLOAT,@환수율17)
			SET @n환수율18 = CONVERT(FLOAT,@환수율18)
			SET @n환수율19 = CONVERT(FLOAT,@환수율19)
			SET @n환수율20 = CONVERT(FLOAT,@환수율20)
			SET @n환수율21 = CONVERT(FLOAT,@환수율21)
			SET @n환수율22 = CONVERT(FLOAT,@환수율22)
			SET @n환수율23 = CONVERT(FLOAT,@환수율23)
			SET @n환수율24 = CONVERT(FLOAT,@환수율24)
			SET @n환수율25 = CONVERT(FLOAT,@환수율25)
			SET @n승환율   = CONVERT(FLOAT,@승환율)
		END TRY
		BEGIN CATCH
		    SELECT @nMsg  = '환수규정 등록에 실패 하였습니다.'
			RAISERROR(@nMsg,16, 1, '', '', '')
			RETURN
		END CATCH

		UPDATE A SET  
			 본부		  = @사업단
			,지사		  = @본부
			,지점		  = @지점
			,센터           = @센터
			,보험사코드	  = @보험사코드
			,보험사구분	  = @보험사구분
			,상품구분     = @상품구분
			,직급	      = @직급
			,시작일자     = @시작일자
			,종료일자     = @종료일자
			,지급구분     = @지급구분
            ,환수율1      = @n환수율1
			,환수율2      = @n환수율2
			,환수율3      = @n환수율3
			,환수율4      = @n환수율4
			,환수율5      = @n환수율5
			,환수율6      = @n환수율6
			,환수율7      = @n환수율7
			,환수율8      = @n환수율8
			,환수율9      = @n환수율9
			,환수율10     = @n환수율10
			,환수율11     = @n환수율11
			,환수율12     = @n환수율12
			,환수율13     = @n환수율13
			,환수율14     = @n환수율14
			,환수율15     = @n환수율15
			,환수율16     = @n환수율16
			,환수율17     = @n환수율17
			,환수율18     = @n환수율18		
			,환수율19     = @n환수율19
			,환수율20     = @n환수율20
			,환수율21     = @n환수율21
			,환수율22     = @n환수율22
			,환수율23     = @n환수율23
			,환수율24     = @n환수율24
			,환수율25     = @n환수율25
			,승환율       = @n승환율
			,비고         = @비고
			,종료구분     = @종료구분
            ,규정타입적용 = @규정타입적용
            ,규정타입     = @규정타입
			,등록자	      = @등록자	   
		FROM	지급_환수규정_메가에프 A
		WHERE	SEQ = @SEQ
	  
		IF @@ROWCOUNT = 0 
			INSERT INTO 지급_환수규정_메가에프(본부,지사,지점,센터,보험사코드,보험사구분,상품구분,직급,시작일자,종료일자,지급구분
				,환수율1,환수율2,환수율3,환수율4,환수율5,환수율6,환수율7,환수율8,환수율9,환수율10
				,환수율11,환수율12,환수율13,환수율14,환수율15,환수율16,환수율17,환수율18,환수율19,환수율20
				,환수율21,환수율22,환수율23,환수율24,환수율25
				,승환율
				,비고,종료구분,규정타입적용,규정타입,등록자,시스템일자
			) VALUES (@사업단,@본부,@지점,@센터,@보험사코드,@보험사구분,@상품구분,@직급,@시작일자,@종료일자,@지급구분
					,@n환수율1,@n환수율2,@n환수율3,@n환수율4,@n환수율5,@n환수율6,@n환수율7,@n환수율8,@n환수율9,@n환수율10
					,@n환수율11,@n환수율12,@n환수율13,@n환수율14,@n환수율15,@n환수율16,@n환수율17,@n환수율18,@n환수율19,@n환수율20
					,@n환수율21,@n환수율22,@n환수율23,@n환수율24,@n환수율25
					,@n승환율
					,@비고,@종료구분,@규정타입적용,@규정타입,@등록자,GETDATE()
			)
	END	 
	
	IF @구분 = 'D'
		DELETE 지급_환수규정_메가에프 WHERE SEQ = @SEQ	

END

