-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.24
-- Description:	수수료외지급 건별 - 엑셀매칭

-- exec P_CommissionTheRestPayRowData_수수료외지급건별_엑셀 '1',NULL,'메리츠화재','712243580'

-- exec P_CommissionTheRestPayRowData_수수료외지급건별_엑셀 '0','2909004','KB손보',NULL
-- =============================================
CREATE PROCEDURE [dbo].[P_CommissionTheRestPayRowData_수수료외지급건별_엑셀]
@TABINDEX		AS NVARCHAR(1)
, @AGENCYCODE	AS NVARCHAR(20)
, @ISRCORPCD	AS NVARCHAR(40)
, @JOINCODE		AS NVARCHAR(20)
AS
BEGIN
	
	SET NOCOUNT ON;

	IF @TABINDEX = '0'
		BEGIN
		IF EXISTS	(
				SELECT	1
				FROM	점포_원수사등록지사코드	A
						inner join SY_HRCODE B on B.CL_CODE = 'IS01' and A.보험사코드 = B.CD_CODE
				WHERE	A.등록지사코드 = RTRIM(LTRIM(@AGENCYCODE))
				AND		B.NM_CODE	   = RTRIM(LTRIM(@ISRCORPCD))
				)
			BEGIN
				SELECT	CM.본부		
				,		CM.지사		
				,		CM.지점
				,		BC.보험사코드		

				FROM	점포_원수사등록지사코드			BC
						LEFT OUTER JOIN 점포마스터		CM	ON BC.점포코드 = CM.점포코드
						inner join SY_HRCODE			B	ON B.CL_CODE = 'IS01' and BC.보험사코드 = B.CD_CODE

				WHERE	BC.등록지사코드 = RTRIM(LTRIM(@AGENCYCODE))
				AND		B.NM_CODE	    = RTRIM(LTRIM(@ISRCORPCD))
				;
			END
		END

	ELSE IF @TABINDEX = '1'
		BEGIN
		IF EXISTS	(
				SELECT	1
				FROM	사원_사용인코드					JC
						inner join SY_HRCODE			B	ON B.CL_CODE = 'IS01' and JC.보험사코드 = B.CD_CODE

				WHERE	사용인코드	= @JOINCODE
				AND		B.NM_CODE	= RTRIM(LTRIM(@ISRCORPCD))
				)
			BEGIN
				SELECT	HU.본부		
				,		HU.지사		
				,		HU.지점		
				,		HU.사원코드
				,		HU.사원명

				,		JC.보험사코드

				FROM	사원_사용인코드					JC
						LEFT OUTER JOIN 사원마스터		HU	ON JC.사원코드 = HU.사원코드
						inner join SY_HRCODE			B	ON B.CL_CODE = 'IS01' and JC.보험사코드 = B.CD_CODE

				WHERE	JC.사용인코드	= @JOINCODE
				AND		B.NM_CODE		= RTRIM(LTRIM(@ISRCORPCD))
				;
			END
		END
END

