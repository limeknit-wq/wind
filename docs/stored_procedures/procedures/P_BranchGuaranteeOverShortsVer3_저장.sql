

CREATE PROC [dbo].[P_BranchGuaranteeOverShortsVer3_저장]
/*========================================================*/
-- 작성일	:	2016.06.21
-- 작성자	:	
-- 설명		:	지점입보현황 Ver3 - 저장
-- 변경이력	:	2015.12.14
--				최고수수료년월, 최고수수료금액 추가
/*========================================================*/
@업적년월				AS	NVARCHAR(6)
,@지점					AS	NVARCHAR(10)
,@본점여부					AS	NVARCHAR(1)
,@점포구분					AS	NVARCHAR(10)
,@점포장					AS	NVARCHAR(30)
,@지사장확약서				AS	NVARCHAR(1)
,@설립승인일				AS	NVARCHAR(8)
,@영업월					AS	SMALLINT
,@확정액3분의1				AS	NUMERIC(18, 0)
,@산출액3분의1				AS	NUMERIC(18, 0)
,@입보총액					AS	NUMERIC(18, 0)
,@입보율					AS	NUMERIC(10, 4)
,@과부족3분의1				AS	NUMERIC(18, 0)
,@전월수수료				AS	NUMERIC(18, 0)
,@전전월수수료				AS	NUMERIC(18, 0)
,@전전전월수수료			AS	NUMERIC(18, 0)
,@직3평균수수료				AS	NUMERIC(18, 0)
,@당월예상수수료			AS	NUMERIC(18, 0)
--2015.12.14
,@최고수수료년월			AS	NVARCHAR(6)
,@최고수수료금액			AS	NUMERIC(18, 0)

,@근저당권					AS	NUMERIC(18, 0)
,@근저당과부족				AS	NUMERIC(18, 0)
,@질권설정					AS	NUMERIC(18, 0)
,@현금예치					AS	NUMERIC(18, 0)
,@회사주식					AS	NUMERIC(18, 0)
,@위험충당금				AS	NUMERIC(18, 0)
,@위험충당금환급			AS	NUMERIC(18, 0)
,@위험충당금잔액			AS	NUMERIC(18, 0)
,@직3평균수수료20p			AS	NUMERIC(18, 0)
,@협회등록지점담보합계		AS	NUMERIC(18, 0)
,@협회미등록지점담보합계	AS	NUMERIC(18, 0)

,@등록사원코드				AS	NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

		UPDATE 	BR_GUARANTEE_SHORTS_BRANCH_VER3
		SET		본점여부					= @본점여부
		,		점포구분					= @점포구분
		,		점포장						= @점포장
		,		지사장확약서				= @지사장확약서
		,		설립승인일					= @설립승인일
		,		영업월						= @영업월
		,		확정액3분의1				= @확정액3분의1
		,		산출액3분의1				= @산출액3분의1
		,		입보총액					= @입보총액
		--,		IPBO_RATE					= @IPBO_RATE / 100
		--2015.10.05
		,		입보율						=	CASE WHEN @확정액3분의1 = 0
												THEN	1
												ELSE	@입보총액 / @확정액3분의1
												END
		,		과부족3분의1				= @과부족3분의1
		,		전월수수료					= @전월수수료
		,		전전월수수료				= @전전월수수료
		,		전전전월수수료				= @전전전월수수료
		,		직3평균수수료				= @직3평균수수료
		,		당월예상수수료				= @당월예상수수료
		--2015.12.14
		,		최고수수료년월				= @최고수수료년월
		,		최고수수료금액				= @최고수수료금액

		,		근저당권					= @근저당권
		,		근저당과부족				= @근저당과부족
		,		질권설정					= @질권설정
		,		현금예치					= @현금예치
		,		회사주식					= @회사주식
		,		위험충당금					= @위험충당금
		,		위험충당금환급				= @위험충당금환급
		,		위험충당금잔액				= @위험충당금잔액
		,		직3평균수수료20p			= @직3평균수수료20p
		,		협회등록지점담보합계		= @협회등록지점담보합계
		,		협회미등록지점담보합계		= @협회미등록지점담보합계

		,		수정사원코드				= @등록사원코드 
		,		수정일자					= GETDATE()

		WHERE	업적년월				= @업적년월
		AND		점포코드					= @지점
		;

/*	
	ELSE IF @MOD = 'D'
	BEGIN
		DELETE
		FROM	BR_GUARANTEE_SHORTS_BRANCH_VER3
		WHERE	ACCYYMM = @ACCYYMM
		AND		CD_BRANCH = @CD_BRANCH
		;
	END
*/

END

