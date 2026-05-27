

CREATE PROCEDURE [dbo].[P_점포_시점별_생성]
/*========================================================*/
-- 작성일	:	2016.06.07
-- 작성자	:	
-- 설명		:	시점별 회사정보 생성
-- 변경이력	:	
-- EXEC P_점포_시점별_생성 '201210', 'ADMIN'
-- SELECT CONVERT(NVARCHAR(6), GETDATE(), 112)
/*========================================================*/
 @조직변경월		AS	NVARCHAR(6)
,@등록사원코드		AS	NVARCHAR(10)
AS
BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON


	--기존자료 삭제
	IF EXISTS	(
				SELECT	1
				FROM	IS_ACCCOMPANYCLASS
				WHERE	DT_REORG = @조직변경월
				)
		DELETE	
		FROM	IS_ACCCOMPANYCLASS
		WHERE	DT_REORG = @조직변경월
		;

	--마감된 회사(사업장)정보 등록
	INSERT INTO IS_ACCCOMPANYCLASS
	(	DT_REORG
	,	CD_COMPANY
	,	CD_DEPT
	,	CD_OUT_COMPANY
	,	NM_TEXT
	,	NM_COMPANY
	,	NM_COMPANY_CH
	,	NM_COMPANY_EN
	,	GB_COMPANY
	,	CD_REGION
	,	BJ_COMPANY
	,	NO_INS
	,	NO_LEGAL
	,	NM_ADDR
	,	NM_ADDR_CH
	,	NM_ADDR_EN
	,	NO_POST
	,	NM_CHIEF
	,	NM_CHIEF_CH
	,	NM_CHIEF_EN
	,	NO_HP
	,	NO_TEL
	,	NO_FAX
	,	DT_BIRTH
	,	NM_TYPE
	,	NM_ITEM
	,	YN_BS
	,	CD_TAXOFFICE
	,	NM_TAXOFFICE
	,	CLERKNM
	,	CLERKTEL
	,	ACCAUTHORITY
	,	ACCMETHOD
	,	OPENDT
	,	CLOSEDT
	,	YN_CONTRACT
	,	NO_SOCIETY
	,	SOCENT_CHIEF
	,	NO_USESEAL	
	,	YN_USE
	,	YN_INCOME
	,	YN_LEASEDISPLAY
	,	NO_SORT
	,	NO_SORT2
	,	GR_COMPANY

	,	NO_REGIST
	,	DT_REGIST
	,	NO_MODIFY
	,	DT_MODIFY
	)
	SELECT	@조직변경월			--DT_REORG
	,		과거점포코드		--CD_COMPANY
	,		점포코드			--CD_DEPT
	,		도입점포코드		--CD_OUT_COMPANY
	,		점포명				--NM_TEXT
	,		점포명				--NM_COMPANY
	,		''					--NM_COMPANY_CH	
	,		''					--NM_COMPANY_EN
	,		점포구분			--GB_COMPANY	
	,		지역코드			--CD_REGION
	,		직할점포코드		--BJ_COMPANY
	,		''					--NO_INS
	,		''					--NO_LEGAL
	,		주소				--NM_ADDR
	,		''					--NM_ADDR_CH
	,		''					--NM_ADDR_EN
	,		우편번호			--NO_POST
	,		''					--NM_CHIEF
	,		''					--NM_CHIEF_CH
	,		''					--NM_CHIEF_EN
	,		휴대폰				--NO_HP
	,		전화번호			--NO_TEL
	,		팩스번호			--NO_FAX
	,		설립승인일			--DT_BIRTH
	,		''					--NM_TYPE
	,		''					--NM_ITEM
	,		직할여부			--YN_BS
	,		''					--CD_TAXOFFICE
	,		''					--NM_TAXOFFICE
	,		''					--CLERKNM
	,		''					--CLERKTEL
	,		수수료대상유무		--ACCAUTHORITY
	,		''					--ACCMETHOD
	,		협회신고일			--OPENDT
	,		협회폐쇄일			--CLOSEDT
	,		본지사계약			--YN_CONTRACT
	,		협회지점번호		--NO_SOCIETY
	,		협회등록지점장명	--SOCENT_CHIEF
	,		사용인감번호		--NO_USESEAL	
	,		사용여부			--YN_USE
	,		소득정산대상유무	--YN_INCOME
	,		점포영업유무		--YN_LEASEDISPLAY
	,		순서1
	,		순서2
	,		지사등급			--GR_COMPANY
	
	,		@등록사원코드
	,		GETDATE()
	,		@등록사원코드
	,		GETDATE()
	FROM	점포마스터
	;
	
END

