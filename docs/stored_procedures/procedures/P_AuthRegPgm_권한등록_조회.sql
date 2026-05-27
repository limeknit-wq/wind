-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.19
-- Description:	시스템 권한 등록 조회

-- DROP PROCEDURE [P_SystemAuthorityPgm_시스템권한등록_저장]
-- =============================================
CREATE PROCEDURE [dbo].[P_AuthRegPgm_권한등록_조회]
@MOD			AS NVARCHAR(1)
,@조직레벨		AS NVARCHAR(10)

,@권한코드		AS NVARCHAR(10)
,@회사구분      varchar(50) = ''
AS
BEGIN

 
	SET NOCOUNT ON;
	 

	IF @MOD = 'L'
	BEGIN
		SELECT	권한코드
				, 권한명
				, 권한분류
				, (case when 사용여부 = 'T' then 1 else 0 end) as 사용여부
				, 순서
				, 권한조회명칭
				, 회사구분 
				, 구분1
				, 구분1_순서
				, 구분2
				, 구분2_순서
				, 등록사원코드
				, 등록일자
				, 수정사원코드
				, 수정일자
		FROM	SY_권한관리

		WHERE	권한분류 LIKE @조직레벨 +'%'
		 -- AND   회사구분 LIKE isnull(@회사구분,'')+'%'

		ORDER BY 권한분류, 순서
	END

	ELSE IF @MOD = 'S'
	BEGIN

	    select 사업단명 as 본부명, 본부명 as 지사명, 지점명, 사원코드, 사원명, 직책, 권한코드, 조직권한코드, 조직권한명 , b.YN_USE as 로그인여부
	  	 from 사원마스터V a
		   inner join SY_SYSUSER b on a.사원코드 = b.ID_USER 
		 where 권한코드 = @권한코드
		 order by 사업단,본부,지점
		/*SELECT		  HM.본부명
					, HM.지사명
					, HM.지점명
					, HM.사원코드
					, HM.사원명
					, HM.직책
					, SA.권한코드
			
		FROM		SY_권한관리 SA
		INNER JOIN	사원마스터V HM ON SA.권한코드 = HM.권한코드

		WHERE		SA.권한코드 = @권한코드
		*/
	END

	ELSE IF @MOD = 'C'
	BEGIN
		SELECT	권한코드
				,권한명, 권한조회명칭
		FROM	SY_권한관리
		WHERE	사용여부 = 'T'
	END
END

 
