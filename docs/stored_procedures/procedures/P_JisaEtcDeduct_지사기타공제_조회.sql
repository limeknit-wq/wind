-- =============================================
-- Author:		S.H.J
-- Create date: 2017.01.11
-- Description:	기타공제1
-- =============================================
CREATE PROCEDURE [dbo].[P_JisaEtcDeduct_지사기타공제_조회]
@TABINDEX		AS INT			= 0
,@점포코드		AS VARCHAR(10)	= ''
,@업적년월      as varchar(8)   = '' 
,@항목			AS VARCHAR(10)	= ''

AS
BEGIN
 
	SET NOCOUNT ON;
	

	IF @TABINDEX = 0
	BEGIN
		select	a.업적년월, a.신청일자, a.일련번호
		,		a.지사, isnull((select 점포명 from 점포마스터 where 점포코드 = a.지사), '') as 지사명
		,		a.지점, isnull((select 점포명 from 점포마스터 where 점포코드 = a.지점), '') as 지점명
		,		a.접수사원코드, isnull((select 사원명 from 사원마스터 (nolock) where 사원코드 = a.접수사원코드), '') as 접수사원명
		,		a.받는사원코드
		,		a.받는사원명
		,		a.장소, a.상조용품금액, a.배송료, a.공제대상금액
		,		a.등록사원코드, isnull((select 사원명 from 사원마스터 (nolock) where 사원코드 = a.등록사원코드), '') as 등록사원명
		,		a.수정사원코드, isnull((select 사원명 from 사원마스터 (nolock) where 사원코드 = a.수정사원코드), '') as 수정사원명
		,		a.등록일자, a.수정일자

		--select *  update a set 업적년월 = left(신청일자,6) from	지사공제_기타공제1_상조용품 a
		from	지사공제_기타공제1_상조용품 a
				inner join 사원마스터v b on a.접수사원코드 = b.사원코드
				inner join F_ORG_TopDown(@점포코드) as c on b.점포코드 = c.점포코드
		where	a.업적년월 = @업적년월 -- between @신청시작일자 and @신청종료일자
		order by a.등록일자 desc	
	END

	ELSE IF @TABINDEX = 1
	BEGIN
		select	a.업적년월, a.신청일자, a.일련번호
		,		a.지사, isnull((select 점포명 from 점포마스터 where 점포코드 = a.지사), '') as 지사명
		,		a.지점, isnull((select 점포명 from 점포마스터 where 점포코드 = a.지점), '') as 지점명
		,		a.구매사원코드, isnull(b.사원명, '') as 구매사원명
		,		a.적요, a.적립금사용액, a.비고
		,		a.등록사원코드, isnull((select 사원명 from 사원마스터 (nolock) where 사원코드 = a.등록사원코드), '') as 등록사원명
		,		a.수정사원코드, isnull((select 사원명 from 사원마스터 (nolock) where 사원코드 = a.수정사원코드), '') as 수정사원명
		,		a.등록일자, a.수정일자
	   from	지사공제_기타공제1_증권파일 a
				inner join 사원마스터v b
				on a.구매사원코드 = b.사원코드
				inner join F_ORG_TopDown(@점포코드) as c
				on b.팀 = c.팀
		where   a.업적년월 = @업적년월   --	a.신청일자 between @신청시작일자 and @신청종료일자
		order by a.등록일자 desc		

	END

	ELSE IF @TABINDEX = 2
	BEGIN
		select  a.업적년월,	a.신청일자, a.일련번호
		,		a.지사, isnull((select 점포명 from 점포마스터 where 점포코드 = a.지사), '') as 지사명
		,		a.지점, isnull((select 점포명 from 점포마스터 where 점포코드 = a.지점), '') as 지점명
		,		d.우편번호, d.주소, d.협회신고일, d.협회지점번호
		,		a.지점장코드, isnull(b.사원명, '') as 지점장사원명
		,		a.증권번호, a.보험료공제액, a.비고
		,		a.등록사원코드, isnull((select 사원명 from 사원마스터 (nolock) where 사원코드 = a.등록사원코드), '') as 등록사원명
		,		a.수정사원코드, isnull((select 사원명 from 사원마스터 (nolock) where 사원코드 = a.수정사원코드), '') as 수정사원명
		,		a.등록일자, a.수정일자
    	from	지사공제_기타공제1_화재보험 a
				inner join 사원마스터v b
				on a.지점장코드 = b.사원코드
				inner join F_ORG_TopDown(@점포코드) as c
				on b.점포코드 = c.점포코드
				inner join 점포마스터 d
				on a.지점 = d.점포코드
		where	a.업적년월  = @업적년월    --a.신청일자 between @신청시작일자 and @신청종료일자
		order by a.등록일자 desc

	END

	ELSE IF @TABINDEX = 3
	BEGIN
		select	a.업적년월, a.신청일자, a.일련번호
		,		a.지사, isnull((select 점포명 from 점포마스터 where 점포코드 = a.지사), '') as 지사명
		,		a.지점, isnull((select 점포명 from 점포마스터 where 점포코드 = a.지점), '') as 지점명
		,		a.항목구분, a.적요, a.공제액, a.비고
		,		a.등록사원코드, isnull((select 사원명 from 사원마스터 (nolock) where 사원코드 = a.등록사원코드), '') as 등록사원명
		,		a.수정사원코드, isnull((select 사원명 from 사원마스터 (nolock) where 사원코드 = a.수정사원코드), '') as 수정사원명
		,		a.등록일자, a.수정일자
    	from	지사공제_기타공제1_기타항목 a
				inner join F_ORG_TopDown(@점포코드) as b
				on a.지점 = b.점포코드
		where	a.업적년월  = @업적년월    --a.신청일자 between @신청시작일자 and @신청종료일자
		
		and		a.항목구분 LIKE ISNULL(@항목,'')+'%'
		order by a.등록일자 desc	

	END
END

