/*

select * from 사원_입사신청서

Desc : 위촉 후보자 조회
made by IC,Kim
2019.02.22

P_FpNewMember_입사신청서_조회  0,'20190202','20190627','0000000001','','','002333','B'
P_FpNewMember_입사신청서_조회  0,'20190202','20190427','0000000001','','','002013',''

*/
--exec P_FpNewMember_입사신청서_조회
--NULL				
--,N''				
--,N''				
--,N'0000000001'	
--,N''				
--,NULL				
--,'001690'				
--,N''				
--,N'R'				
--,N'20190615'	

-- exec P_FpNewMember_입사신청서_조회 NULL	,N'',N'',N'0000000001',N'',NULL	,'001690',N'',N'R',N'20190619'
--  exec P_FpNewMember_입사신청서_조회_kic  0,'20190801','20190822','0000000001','','','','','',''	

-- select 등록교육수료일_생보,등록교육수료일_3보,* from 사원_입사신청서 where 입사자_사원코드 = '001690'

-- exec P_FpNewMember_입사신청서_조회 NULL,NULL,NULL,N'0000000001',NULL,NULL,NULL,NULL,N'R',N'20190619'

-- exec P_FpNewMember_입사신청서_조회 NULL,'20190701',N'20190701',N'0000000001',N'',NULL,NULL,N'R',N'B'
-- exec P_FpNewMember_입사신청서_조회 NULL,NULL,NULL,N'0000000743',NULL,NULL,NULL,NULL,N'R',N'20190701'

-- exec P_FpNewMember_executives_입사신청서_조회 N'104',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL

-- exec P_FpNewMember_executives_입사신청서_조회 NULL,N'20000101',N'99991231',N'0000000000',N'',N'',NULL,NULL,NULL,N'A'

-- exec P_FpNewMember_executives_입사신청서_조회 NULL,N'20200301',N'20200325',N'0000000000',N'',N'',NULL,NULL,NULL,N'A'

CREATE proc [dbo].[P_FpNewMember_executives_입사신청서_조회]						--	exec P_FpNewMember_executives_입사신청서_조회
	@일련번호			bigint		= 0											--	NULL
	, @조회시작일		varchar(8)	= ''										--	,N'20200301'
	, @조회종료일		varchar(8)	= ''										--	,N'20200325'
	, @직상점포코드		varchar(10)	= ''										--	,N'0000000000'
	, @재직구분			varchar(3)	= ''										--	,N''
	, @승인상태			varchar(3)	= ''										--	,N''
	, @멘토_사원코드	varchar(10)	= ''										--	,NULL
	, @신청자_사원코드	varchar(10)	= '' 										--	,NULL
	, @조회일자구분		varchar(1)	= ''    -- A:신청일자, B:위촉예정일			--	,NULL
	, @조회구분			varchar(1)	= ''										--	,N'A'
	, @위촉예정일		varchar(8)	= ''
	, @본사승인제외여부	varchar(2) =''

as
	SET NOCOUNT ON;

 	DECLARE
		@현재일자			VARCHAR(8) = ''
		,@현재년			VARCHAR(4) = ''
		,@현재월			VARCHAR(2) = ''
		,@현재일			VARCHAR(2) = ''

	--현재날자 가져오기(년,월,일 변환)
	SET @현재일자	= CONVERT(VARCHAR(8),GETDATE(),112);
	SET	@현재년		= LEFT(@현재일자,4)
	SET	@현재월		= SUBSTRING(@현재일자,5,2)
	SET	@현재일		= RIGHT(@현재일자,2)

	--set @조회구분 = isnull(@조회구분, 'A')
	set @직상점포코드 = isnull(@직상점포코드,'0000000000')

	IF (ISNULL(@일련번호,0) = 0 )
	BEGIN  -- 조건별 조회
	
		if (@조회구분 = 'A') -- 후보자에서 조회시....
		BEGIN
			select	a.일련번호
					, a.신청일자
					, b.사업단명 
					, b.본부명
					--, b.지점명 as 지사명
					, b.지점명
					, b.센터명 
					, b.팀명
					, b.사원명
					, b.사원코드 
					, a.주민번호앞+'-'+a.주민번호뒤 as 주민번호
					, b.권한명
					, COM.NM_CODE AS 직급명
					, sogae.사원명 as 소개자
					, a.신청자_사원코드
					, case ISNULL(a.사업단_승인완료일,'') when '' 
														  THEN '01'
														  ELSE '02' END AS 사업단처리상태
					, a.사업단_승인완료일
					, a.사업단_승인자
					, a.사업단_미승인사유
					, a.본사_승인완료일
					, a.본사_승인자
					, APP.사원명 AS 본사_승인자명
					, a.본사_미승인사유
					, hr.NM_CODE 재직구분
					, g1.사원명 as 신청사원명
					, '' AS 위촉서류 
					, B.재직구분명 AS 재직구분명

					, 진행상태 AS 승인상태
					, B.소속조직명

			from	사원_후보자_임직원 AS a
			inner join 사원마스터v b(nolock) on a.사원코드 = b.사원코드 --and convert(varchar(8),dateadd(M,1,@조회종료일),112) between b.시작년월 and b.종료년월 
			inner join F_ORG_TopDown(@직상점포코드) Dept on b.직상점포코드 = Dept.점포코드 
			left outer join 사원마스터 sogae(nolock) on a.신청자_사원코드 = sogae.사원코드 
			--left outer join 사원마스터 mentor(nolock) on (case when isnull(a.멘토_사원코드,'') ='' then b.Mentor사번 else a.멘토_사원코드 end) = mentor.사원코드 
			-- 팀에 따라 멘토 적용되게하자
			left outer join 사원마스터 mentor(nolock) on  b.Mentor사번  = mentor.사원코드
 
			left outer join 사원마스터 g1(nolock) on a.신청자_사원코드 = g1.사원코드 	  
			left outer join sy_hrcode  hr(nolock) on b.재직상세 = hr.cd_code and hr.cl_code ='HU212'
			--left outer join ( select Mentor사번, count(*) 멘티인원 from 사원마스터v(nolock) where Mentor사번 is not null  group by Mentor사번)  MT on a.멘토_사원코드 = MT.Mentor사번
			--left outer join 사원_교육관리 G2(nolock) on a.입사자_사원코드 = G2.사원코드 
			--     and G2.신청일자 = (select max(신청일자) from 사원_교육관리 where 사원코드 = a.입사자_사원코드)
			left outer join SY_HRCODE AS COM (nolock) on  a.직급코드 = COM.CD_CODE and COM.CL_CODE = 'IS10'
			left outer join 사원마스터 AS APP(nolock) on  a.본사_승인자  = APP.사원코드
			where	a.신청일자 between @조회시작일 and @조회종료일
			and		isnull(a.진행상태,'') like isnull(@승인상태,'')+'%' 
			and		isnull(b.재직상세,'') like isnull(@재직구분,'')+'%' 
			and		isnull(a.사원코드,'') like isnull(@신청자_사원코드,'')+'%' 
			and CASE WHEN @본사승인제외여부 = 'T' THEN ISNULL(a.진행상태,'') ELSE '1' END 
			<> CASE WHEN @본사승인제외여부 = 'T' THEN '02' ELSE '2' END
			-- and a.승인상태 not in ('06') -- 미위촉퇴사는 제외...
			ORDER BY A.등록일자 DESC
		END		  

	END else
	begin   -- 일련번호를 가지고 상세 조회
	
	     select		A.일련번호
					, A.신청일자
					, A.신청자_사원코드
					, A.입사일자
					, A.진행상태
					, A.사업단_승인완료일
					, A.사업단_승인자
					, A.사업단_미승인사유
					, A.본사_승인완료일
					, A.본사_승인자
					, A.본사_미승인사유
					, A.직상점포코드
					, A.성명
					, A.사원코드
					, A.주민번호앞
					, A.주민번호뒤
					, A.주민번호앞+A.주민번호뒤 AS 주민번호
					, A.증명사진_파일명
					, A.증명사진_파일경로
					, A.영문명
					, A.직급코드
					, COM.NM_CODE AS 직급명
					, A.직책코드 AS 조직권한코드
					, A.권한코드 
					, A.우편번호
					, A.주소
					, A.주소상세
					, A.휴대폰1
					, A.휴대폰2
					, A.휴대폰3
					, A.이메일
					, hu.소득구분_근로소득
					, hu.소득구분_기타소득
					, hu.소득구분_사업소득
					, hu.소득구분_입력항목
					, A.유치사원
					, A.실제생일
					, A.생일음양
					, A.내외국인
					, A.국적
					, A.체류정보
					, A.개명여부
					, A.개명전이름
					, A.장애인구분
					, A.계좌_관계
					, A.계좌_은행코드
					, A.계좌_예금주
					, A.계좌_계좌번호
					, A.계좌_비고
					, hu.내근여부
					, A.등록사원코드
					, A.등록일자
					, A.수정사원코드
					, A.수정일자 
					, hu.사업단 AS 채널
					, hu.본부
					--, hu.지사
					, hu.지점
					, hu.센터 
					, hu.팀  
					, isnull(hu.재직상세,'108') as 입사자_재직상세
					, hu.재직구분
					, hu.소속조직명
					, A.직통번호1
					, A.직통번호2
					, A.직통번호3
					, A.협회_고유번호
					, A.생보협회_신청여부
					, A.생보협회_자격
					, A.생보협회_경력여부
					, A.생보협회_등록일자
					, A.생보협회_보험사
					, A.손보협회_신청여부
					, A.손보협회_경력여부
					, A.손보협회_자격
					, A.손보협회_등록일자
					, A.손보협회_보험사
					, hu.협회지점번호 AS 협회지점번호
	 				, hu.협회신고명 AS 협회신고명
					, SA.구비서류_윤리준법서약서
					, SA.구비서류_보안서약서
					, SA.구비서류_메가넷권한생성신청서
					, SA.구비서류_주민등록등본
					, SA.구비서류_자격증사본
					, SA.구비서류_최종학력증명서
					, SA.구비서류_근로계약서
					, SA.구비서류_급여항목엑셀파일
					, SA.구비서류_차량등록증
					, SA.구비서류_가족관계증명서
					, SA.구비서류_장애인증명서
					, a.재입사여부
		
			from	사원_후보자_임직원 as a (nolock)
			left outer join 사원마스터V_상세 AS hu (nolock) on a.사원코드 = hu.사원코드 
			left outer join SY_HRCODE AS COM (nolock) on  a.직급코드   = COM.CD_CODE and COM.CL_CODE = 'IS10'
		--	left outer join 점포마스터V AS HM (nolock) on hu.점포코드 = HM.점포코드
			left outer join 사원_내근상세정보V AS SA (nolock) on a.사원코드 = SA.사원코드
			where a.일련번호 = @일련번호  
	end
	

 