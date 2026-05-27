-- =============================================
-- Author:		김정기
-- Create date: 2019.11.27
-- Description:	

-- select 수금사원코드,* from 계약마스터 where 계약상태 = 'C01' and 보험사코드 = 'ISR103'

--	exec P_AffiliateCompanyFire_보험사해촉_계약데이터_조회 '0000000000','ISR201','M010258'
--	exec P_AffiliateCompanyFire_보험사해촉_계약데이터_조회 ,'ISR101','M420627,M420627,M214404'
-- =============================================
CREATE PROCEDURE [dbo].[P_AffiliateCompanyFire_보험사해촉_계약데이터_조회]
	@점포코드			VARCHAR(10) = ''	
	,@보험사코드		VARCHAR(10) = ''	
	,@사원코드			VARCHAR(MAX) = ''
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    
	DECLARE
		@STRSQL		 VARCHAR(MAX) = ''

	SET @사원코드 =  REPLACE(@사원코드,',',''',''')
	SET @사원코드 = ''''+@사원코드+''''

	SET @STRSQL =		' SELECT A.보험사코드										'
						+' 		, A.보험사명										'
						+' 		, A.수금사원코드									'
						+' 		, C.사원명 AS 수금사원명							'
						+' 		, A.증권번호										'
						+' 		, A.계약자명										'
						+' 		, A.실보험료										'
						+' 		, A.보종코드										'
						+' 		, A.계약상태										'
						+' 		, B.해촉대상사용인코드										'
						+' 		, D.지점명 AS 지점명								'
						+' 		, B.보험사수금이관대상자_사원코드					'
						+' 		, D.사원명 AS 보험사수금이관대상자_사원명			'
						+' 		, B.보험사수금이관대상자_사용인코드					'
						+' 		, D.변액자격 AS 변액자격							'
						+' FROM	계약마스터V AS A									'
						+' INNER JOIN 												'
						+' 		사원마스터V AS C									'
						+' ON		A.수금사원코드 = C.사원코드 					'
						+' INNER JOIN 												'
						+' 		F_ORG_TOPDOWN('''+@점포코드+''') AS DT				'
						+' ON		C.직상점포코드 = DT.점포코드					'
						+' LEFT OUTER JOIN											'
						+' 		사원_해촉자관리_보험사 AS B							'
						+' ON	A.수금사원코드 = B.해촉대상사원코드					'
						+' AND	A.보험사코드 = B.해촉대상보험사코드					'
						+' LEFT OUTER JOIN											'
						+' 		사원마스터V AS D									'
						+' ON		B.보험사수금이관대상자_사원코드 = D.사원코드	'
						+' WHERE	A.보험사코드    = '''+@보험사코드+'''			'
						+' AND		A.수금사원코드 IN (' +@사원코드+ ')				'
						+' AND		A.계약상태 IN (''C01'',''C07'')					'
	
	
	EXEC (@STRSQL)


	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
