-- =============================================
-- Author:		S.H.J
-- Create date: 2016.03.25
-- Description:	홍보물신청 등록/조회
-- exec P_PRregPgm_홍보물신청등록_조회 'M','0000000001','20150101','20160328','',''
-- drop PROCEDURE P_PR_RegPgm_홍보물신청등록_조회
CREATE PROCEDURE [dbo].[P_PR_RegPgm_홍보물신청등록_조회]
@GBN				AS  NVARCHAR(4)
,@CD_DEPT			AS	NVARCHAR(10)
,@시작일자			AS	NVARCHAR(8)
,@종료일자			AS	NVARCHAR(8)
,@홍보물구분		AS	NVARCHAR(10)
,@CD_BROCHURE		AS	NVARCHAR(10)
,@CD_COMPANY		AS	NVARCHAR(10)

,@ACCYYMM			AS	NVARCHAR(8)
,@대외협력          as  nvarchar(10)
	
AS
BEGIN

	SET NOCOUNT ON;

	if (@대외협력 = '207459') begin
	
	 set  @CD_DEPT = '0000000001' -- 대외협력업체인경우... 
	 set  @홍보물구분 = 'A001'
	end

	IF @GBN = 'CK' -- 마감 체크
		BEGIN
			select	BC.ACCYYMM
					, BC.CD_BROCHURE 
					, BC.CLOSEYN 
			from	IS_BROCHURE_CLOSE BC INNER JOIN 지사공제_기타공제_항목관리 A ON  A.공제_대분류코드 = 'A' AND BC.CD_BROCHURE = A.공제_상세코드
			where	BC.ACCYYMM = @ACCYYMM
			AND		BC.CD_BROCHURE LIKE @CD_BROCHURE + '%'
		END	

	IF @GBN = 'M'
		BEGIN
			select		BR.SEQNO
				,		BR.CD_COMPANY
				,		a.단축본부명 as 본부명
				,		a.지사명
				,		a.지점명
				,		BR.ACCYYMM
				,		BR.CD_BROCHURE
				,		BR.DT_REQUEST
				,		BR.NO_REQUEST
				,		BR.DT_SUBMIT
				,		BR.DT_DELIVERY
				,		BR.NO_DELIVERY
				,		BR.MEMO

				,		S2.휴대폰
				,		S2.전화번호
				,		S2.우편번호 
				--,		LEFT(b.NO_POST, 3) + '-' + RIGHT(b.NO_POST, 3) AS ZIP
				,		S2.주소 
 
			from		IS_BROCHURE BR  
						inner JOIN F_ORG_TopDown(@CD_DEPT)			a		ON  BR.CD_COMPANY	= a.점포코드
						LEFT OUTER JOIN 지사공제_기타공제_항목관리			S1		ON	S1.공제_대분류코드 = 'A' AND BR.CD_BROCHURE = S1.공제_상세코드
						left outer join 점포마스터 S2 on S2.점포코드 = BR.CD_COMPANY
			WHERE		BR.DT_REQUEST BETWEEN @시작일자 AND @종료일자
			AND			isnull(S1.공제_항목코드,'')	like @홍보물구분+'%'
			AND			BR.CD_BROCHURE like @CD_BROCHURE+'%'	
			ORDER BY	a.순서3 
		END 
		 

	IF @GBN = 'DT'
		BEGIN

			SELECT		BR.SEQNO
				,		BR.CD_COMPANY
				,		BR.ACCYYMM
				,		BR.CD_BROCHURE
				,		BR.DT_REQUEST
				,		BR.NO_REQUEST
				,		BR.DT_RECEIVE
				,		BR.DT_SUBMIT
				,		BR.MEMO
				
				,		BR.REQ_NO_EMP
				,		a.사원명
				
				,		b.사원코드		AS NO_MODIFY
				,		b.사원명		AS NM_MODIFY
				
			FROM		IS_BROCHURE								BR
						LEFT OUTER JOIN 사원마스터				a		ON BR.REQ_NO_EMP = a.사원코드 
						LEFT OUTER JOIN 사원마스터				b		ON BR.NO_MODIFY = b.사원코드
						left outer JOIN 지사공제_기타공제_항목관리	S1		ON	S1.공제_대분류코드 = 'A' AND BR.CD_BROCHURE = S1.공제_상세코드

			WHERE		BR.CD_COMPANY = @CD_COMPANY
			ORDER BY	BR.ACCYYMM DESC
		END
END
