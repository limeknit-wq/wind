-- =============================================
-- Author:		S.H.J
-- Create date: 2016.03.04
-- Description:	문서수발대장 조회
-- exec P_DocumentMaster_ET_DOCUMENT_S '1','20170101','20170105','',''

-- EXEC dbo.P_DocumentMaster_ET_DOCUMENT_S '0',N'20150101',N'20160304',N'215760',N'03'
-- =============================================
CREATE PROCEDURE [dbo].[P_DocumentMaster_ET_DOCUMENT_S]
 @TabGbn				AS	NVARCHAR(2)
,@FROM_DATE				AS	NVARCHAR(8)
,@TO_DATE				AS	NVARCHAR(8)
,@NO_EMP				AS	NVARCHAR(10)
,@DOC_TYPE				AS	NVARCHAR(10)



AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	


	IF @TabGbn = '0'	-- 문서 수발 접수부
	begin
		SELECT	DC.APT_DATE, DC.SEQNO, DC.APT_CD_DEPT, b.점포명 as APT_NM_DEPT, DC.APT_NO_EMP, DC.APT_NM_KORNAME, DC.DOC_TYPE, DC.DOC_NUMBER, DC.RLT_ORGAN
				, DC.DOC_TITLE, DC.ATTACH_CNT, DC.RCV_NO_EMP, DC.RCV_NM_KORNAME, DC.RCV_DATE, DC.YN_CONFIRM, DC.KEEP_CD_DEPT,
				c.점포명  as KEEP_점포명, DC.ETC_MEMO
		from	ET_DOCUMENT_RECEIVE DC 
				left outer join 점포마스터 b on DC.APT_CD_DEPT = b.점포코드
				left outer join 점포마스터v c on DC.KEEP_CD_DEPT = c.점포코드
		where	DC.APT_DATE between @FROM_DATE and @TO_DATE
		and		DC.APT_NO_EMP like @NO_EMP+'%'
		and		DC.DOC_TYPE like @DOC_TYPE+'%'
		
		order by DC.APT_DATE desc	
	end



	ELSE IF @TabGbn = '1'	-- 문서 수발 발신부
	begin

		SELECT	DC.SND_YEAR, DC.SND_DATE, DC.SND_CD_DEPT, b.점포명 as SND_NM_DEPT,DC.SND_NO_EMP, DC.SND_NM_KORNAME
				, DC.DOC_TYPE, DC.CLASS_DOC1, DC.CLASS_DOC2, DC.CLASS_DOC1 + DC.CLASS_DOC2 + DC.CLASS_DOC3	AS CLASS_DOC3
				, DC.DOC_NUMBER, DC.SEQ_NUM, DC.RLT_ORGAN, DC.DOC_TITLE
				, DC.ATTACH_CNT, DC.APT_NAME, DC.APT_DATE, DC.YN_CONFIRM, DC.ETC_MEMO
		FROM	ET_DOCUMENT_SENDING	DC 
				left outer join 점포마스터 b on DC.SND_CD_DEPT = b.점포코드
		where	DC.SND_DATE between @FROM_DATE and @TO_DATE
		and		DC.SND_NO_EMP like @NO_EMP+'%'
		and		DC.DOC_TYPE like @DOC_TYPE+'%'
		
		order by DC.SND_YEAR,DC.SEQ_NUM	
	end

	ELSE IF @TabGbn = '2'	-- 내부 결재 문서
	begin
		SELECT	DC.DRF_DATE, DC.SEQNO, DC.DRF_CD_DEPT, b.점포명 as DRF_NM_DEPT, DC.DRF_NO_EMP, DC.DRF_NM_KORNAME, DC.DOC_NUMBER,	DC.DOC_TITLE, DC.ATTACH_CNT
				, DC.APP_NO_EMP, DC.APP_NM_KORNAME, DC.APP_DATE, DC.YN_CONFIRM
				, DC.KEEP_BRANCH,c.점포명 as KEEP_NM_BRANCH, DC.ETC_MEMO
		FROM	ET_DOCUMENT_DRAFT	DC 
				left outer join 점포마스터 b on DC.DRF_CD_DEPT = b.점포코드
				left outer join 점포마스터 c on DC.KEEP_BRANCH = c.점포코드
		where	DC.DRF_DATE between @FROM_DATE and @TO_DATE
		and		DC.DRF_NO_EMP like @NO_EMP+'%'

	end

END

