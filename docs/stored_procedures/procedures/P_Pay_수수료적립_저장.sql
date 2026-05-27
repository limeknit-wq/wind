-- =============================================
-- Author:		오종민
-- Create date: 2017.08.03
-- Description:	FC 적립금관리 - 저장

-- 메가넷 테이블로 변경완료
-- =============================================
CREATE PROCEDURE [dbo].[P_Pay_수수료적립_저장](
	@구분			varchar(1)		= 'm'
	,@본부코드      varchar(10) = ''
    , @적립일자		varchar(10)		= ''
	, @사원코드		varchar(10)		= ''
	, @적립구분		varchar(10)		= ''
	, @금액			numeric(18, 0)	= 0
	, @비고			varchar(200)	= ''
	, @등록사원코드	varchar(10)		= ''
	, @재지급일		varchar(10)		= '' --20171227 화면:지급일자 컬럼 추가 (KYJUNG)
)
AS
BEGIN
	SET NOCOUNT ON;

	if @구분 = 'i' ---------------// 수정, 등록
	BEGIN 
	     IF @본부코드 = '0000004683'  --메가에프 (※2021.10.13 백성흠 추가)
		 BEGIN
		      UPDATE A
		      SET	금액	 = @금액
		           ,비고	 = @비고
		           ,재지급일 = @재지급일
				   ,수정자 = @등록사원코드
				   ,수정일자 = GETDATE()
		      FROM	수수료적립_메가에프 AS A
		      WHERE	적립일자 = @적립일자
		      AND	사원코드 = @사원코드
			  AND   본부코드 = @본부코드
		      AND	적립구분 = @적립구분
              		      
		      IF @@ROWCOUNT = 0
		      BEGIN
		      	   INSERT 수수료적립_메가에프(적립일자, 사원코드, 본부코드, 적립구분, 금액, 재지급일, 비고, 등록자, 시스템일자)
		      	   VALUES (@적립일자, @사원코드, @본부코드, @적립구분, @금액, @재지급일, @비고, @등록사원코드, GETDATE())
		      END
		 END
		 ELSE
		 BEGIN
		      UPDATE A
		      SET	금액	 = @금액
		           ,비고	 = @비고
		           ,재지급일 = @재지급일				  
		      FROM	수수료적립 AS A
		      WHERE	적립일자 = @적립일자
		      AND	사원코드 = @사원코드
			  AND   본부코드 = @본부코드
		      AND	적립구분 = @적립구분
              		      
		      IF @@ROWCOUNT = 0
		      BEGIN
		      	   INSERT 수수료적립(적립일자, 사원코드, 적립구분, 금액, 재지급일, 비고, 본부코드, 등록자)
		      	   VALUES (@적립일자, @사원코드, @적립구분, @금액, @재지급일, @비고, @본부코드, @등록사원코드)
		      END
		 END
	END
 
	IF @구분 = 'd'
	BEGIN
	     IF @본부코드 = '0000004683'  --메가에프 (※2021.10.13 백성흠 추가)
		 BEGIN
		      DELETE A
		      FROM   수수료적립_메가에프 AS A
		      WHERE	적립일자 = @적립일자
		      AND	사원코드 = @사원코드
			  AND   본부코드 = @본부코드
		      AND	적립구분 = @적립구분              
		 END
		 ELSE
		 BEGIN
		      DELETE A
		      FROM   수수료적립 AS A
		      WHERE	적립일자 = @적립일자
		      AND	사원코드 = @사원코드
		      AND	적립구분 = @적립구분
              AND   본부코드 = @본부코드
		 END
	END
END
