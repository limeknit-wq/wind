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
-- exec P_FpNewMember_입사신청서_조회_kic  0,'20190715','20190715','0000000001','','','','','',''	

-- select 등록교육수료일_생보,등록교육수료일_3보,* from 사원_입사신청서 where 입사자_사원코드 = '001690'

-- exec P_FpNewMember_입사신청서_조회 NULL,NULL,NULL,N'0000000001',NULL,NULL,NULL,NULL,N'R',N'20190619'

-- exec P_FpNewMember_입사신청서_조회 NULL,'20190701',N'20190701',N'0000000001',N'',NULL,NULL,N'R',N'B'
-- exec P_FpNewMember_입사신청서_조회 NULL,NULL,NULL,N'0000000743',NULL,NULL,NULL,NULL,N'R',N'20190701'

CREATE proc [dbo].[P_FpNewMember_입사신청서_조회_kic] 
@일련번호          bigint = 0, 
@조회시작일        varchar(8) = '',
@조회종료일        varchar(8) = '',
@직상점포코드      varchar(10) ='',
@승인상태          varchar(3) = '',
@멘토_사원코드     varchar(10)='',
@입사자_사원코드   varchar(10)='', 
@조회일자구분      varchar(1)='' ,   -- A:신청일자, B:위촉예정일

@조회구분          varchar(1) ='',
@위촉예정일		   varchar(8) =''

as
 set nocount on;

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
 set @직상점포코드 = isnull(@직상점포코드,'0000000001')

if (isnull(@일련번호,0) = 0 ) begin  -- 조건별 조회

   if (@조회구분 = 'A') -- 후보자에서 조회시....

       select a.일련번호, a.신청일자, hr2.nm_code as 입사구분, hr3.nm_code as 교육수료, 
		       case when isnull(a.등록교육수료일_생보,'') < isnull(a.등록교육수료일_3보,'') 
					then a.등록교육수료일_3보 
					else a.등록교육수료일_생보 end as 교육수료일,
			   -- G2.수료일 as 교육수료일,
			   b.본부명,b.지점명,b.팀명,b.사원명, b.사원코드,  
			   a.입사자_주민번호앞+'-'+a.입사자_주민번호뒤 as 주민번호, b.권한명, a.위촉예정일, 
			   sogae.사원명 as 소개자,a.소개자_사원코드,

			   mentor.사원명 as 멘토, mentor.사원코드 as mentor_사원코드,

			   mp.사원명 as MP, mp.사원코드 as MP_사원코드,

			   a.위촉제한_본부승인 as 본부승인결과, a.위촉제한_본부승인일,
			   a.본사승인일, a.승인상태,   a.미결사유 , -- c.nm_code 승인상태명
			   hr.NM_CODE 재직구분, g1.사원명 as 신청사원명,
			   case when isnull(위촉제한_신용리스크,'Y') + isnull(위촉제한_보증보험,'N') + isnull(위촉제한_보험사이동,'Y')+isnull(위촉제한_보험업법위반,'Y')+isnull(위촉제한_직전년도소득,'Y')='NYNNN' 
			        then '' else 'Y' end 위촉제한 ,
			   a.멘티_인원 as 멘티인원, a.생보협회_구분 , a.입과월

		  from 사원_입사신청서 a
			 inner join 사원마스터v b(nolock) on a.입사자_사원코드 = b.사원코드 --and convert(varchar(8),dateadd(M,1,@조회종료일),112) between b.시작년월 and b.종료년월 
			 inner join F_ORG_TopDown(@직상점포코드) Dept on b.직상점포코드 = Dept.점포코드 
			 left outer join 사원마스터 sogae(nolock) on a.소개자_사원코드 = sogae.사원코드 
			 --left outer join 사원마스터 mentor(nolock) on (case when isnull(a.멘토_사원코드,'') ='' then b.Mentor사번 else a.멘토_사원코드 end) = mentor.사원코드 
			 -- 팀에 따라 멘토 적용되게하자
			 left outer join 사원마스터 mentor(nolock) on  b.Mentor사번  = mentor.사원코드

			 left outer join 사원마스터 mp(nolock)     on (case when isnull(a.MP_사원코드,'') ='' then b.MP사번 else a.MP_사원코드 end) = mp.사원코드 
			 
			 left outer join 사원마스터 g1(nolock) on a.신청자사원코드 = g1.사원코드 	  
			 left outer join sy_hrcode  hr(nolock) on b.재직상세 = hr.cd_code and hr.cl_code ='HU212'	 	 
			 left outer join sy_hrcode hr2(nolock) on a.입사자_경력여부 = hr2.cd_code and hr2.CL_CODE = 'HU230'	-- 경력구분	
			 left outer join sy_hrcode hr3(nolock) on a.FPTC_구분 = hr3.cd_code and hr3.CL_CODE = 'HU230'	-- FPTC_구분
			 --left outer join ( select Mentor사번, count(*) 멘티인원 from 사원마스터v(nolock) where Mentor사번 is not null  group by Mentor사번)  MT on a.멘토_사원코드 = MT.Mentor사번
			 --left outer join 사원_교육관리 G2(nolock) on a.입사자_사원코드 = G2.사원코드 
	         --     and G2.신청일자 = (select max(신청일자) from 사원_교육관리 where 사원코드 = a.입사자_사원코드) 			 	
		 where  a.신청일자 between @조회시작일 and @조회종료일
		   and isnull(b.재직상세,'') like isnull(@승인상태,'')+'%' 
		   and a.입사자_사원코드 like isnull(@입사자_사원코드,'')+'%' 
		   -- and a.승인상태 not in ('06') -- 미위촉퇴사는 제외...
         order by a.등록일자 desc


   else if (@조회구분 = 'R') --위촉신청서에서 리포트조회시....

		select a.일련번호, a.신청일자, hr2.nm_code as 입사구분, hr3.nm_code as 교육수료, 
		       case when isnull(a.등록교육수료일_생보,'') < isnull(a.등록교육수료일_3보,'') 
					then a.등록교육수료일_3보
					else a.등록교육수료일_생보
					end as 교육수료월,
			   -- G2.수료일 as 교육수료일,
			   b.본부명,b.지점명,b.팀명,b.사원명, b.사원코드,  
			   a.입사자_주민번호앞+'-'+a.입사자_주민번호뒤 as 주민번호, b.권한명, a.위촉예정일, 
			   sogae.사원명 as 소개자,a.소개자_사원코드,

			   mentor.사원명 as 멘토, mentor.사원코드 as mentor_사원코드,
			   mp.사원명 as MP, mp.사원코드 as MP_사원코드,

			   a.위촉제한_본부승인 as 본부승인결과, a.위촉제한_본부승인일,
			   a.본사승인일, a.승인상태,   a.미결사유 , -- c.nm_code 승인상태명
			   hr.NM_CODE 재직구분, g1.사원명 as 신청사원명,
			   case when isnull(위촉제한_신용리스크,'Y') +  isnull(case when (FP.가입가능여부 = 'T' ) then 'Y' else 'N' end,'N') + isnull(위촉제한_보험사이동,'Y')+isnull(위촉제한_보험업법위반,'Y')+isnull(위촉제한_직전년도소득,'Y')='NYNNN' 
			        then '' else 'Y' end 위촉제한 ,
			   a.멘티_인원 as 멘티인원, a.생보협회_구분,

			   b1.사용인코드      as 입사자_MLK사번,
			   sogae1.사용인코드  as 소개자_MLK사번,
			   mentor1.사용인코드 as 멘토_MLK사번,
			   mp1.사용인코드     as MP_MLK사번,
			   a.등록교육수료일_생보,
			   a.등록교육수료일_3보,
			   a.시험_생보,
               a.시험_3보,
			   oj.등록지사코드 as MLK지사코드,

			   --20190430 김정기 추가
			   LEFT(B.주민번호,6) AS 생년월일
			   ,CASE WHEN A.입사구분 = '1' THEN 'Y' ELSE 'N' END AS 재위촉여부

			   ,case when	isnull(위촉제한_신용리스크,'Y')
						--  isnull(case when isnull(FP.사원코드,'') <> '' then 'Y' else 'N' end, 'N')
							+ isnull(case when (FP.가입가능여부 = 'T' ) then 'Y' else 'N' end,'N')
						--	isnull(위촉제한_보증보험,'N') 
							+ isnull(위촉제한_보험사이동,'Y')
							+ isnull(위촉제한_보험업법위반,'Y')
							+ isnull(위촉제한_직전년도소득,'Y')='NYNNN' 
			        then 'N' else 'Y' end 위촉기준미달여부

			   ,(case when a.위촉제한_신용리스크   = 'Y' then '신용Risk,'   else '' end)
			   +(case when  isnull(case when (FP.가입가능여부 = 'T' ) then 'Y' else 'N' end,'N') = 'N' then '보증보험,'   else '' end)
			   +(case when a.위촉제한_보험사이동   = 'Y' then '보험사이동,' else '' end)
			   +(case when a.위촉제한_보험업법위반 = 'Y' then '보험법위반,' else '' end)
			   +(case when a.위촉제한_직전년도소득 = 'Y' then '직전년도소득' else '' end) AS 위촉기준미달항목

			   --,case when isnull(FP.사원코드,'') <> '' then 'Y' else 'N' end
			   , isnull(case when (FP.가입가능여부 = 'T' ) then 'Y' else 'N' end,'N') AS 보증보험가입여부
			   ,case when isnull(FP3.사원코드,'') <> '' then 'Y' else 'N' end AS 분급대상여부
			   , a.입과월+'01' AS 입과월 
			   ,a.FPTC_구분
		  from 사원_입사신청서 a
			 inner join 사원마스터v b(nolock) on a.입사자_사원코드 = b.사원코드 
			 inner join F_ORG_TopDown(@직상점포코드) Dept on b.직상점포코드 = Dept.점포코드 
			 left outer join 사원마스터 sogae(nolock) on a.소개자_사원코드 = sogae.사원코드 
			 
			 --left outer join 사원마스터 mentor(nolock) on (case when isnull(a.멘토_사원코드,'') ='' then b.Mentor사번 else a.멘토_사원코드 end) = mentor.사원코드 
			 left outer join 사원마스터 mentor(nolock) on b.Mentor사번   = mentor.사원코드 


			 left outer join 사원마스터 mp(nolock)     on (case when isnull(a.MP_사원코드,'') ='' then b.MP사번 else a.MP_사원코드 end) = mp.사원코드 
			 -- MLK 사번셋팅
			 left outer join 사원_사용인코드 b1(nolock)      on a.입사자_사원코드 = b1.사원코드      and b1.보험사코드 = 'ISR112' and b1.해촉일자 ='99991231'
			 left outer join 사원_사용인코드 sogae1(nolock)  on a.소개자_사원코드 = sogae1.사원코드  and sogae1.보험사코드 = 'ISR112' and sogae1.해촉일자 ='99991231'
			 left outer join 사원_사용인코드 mentor1(nolock) on (case when isnull(a.멘토_사원코드,'') ='' then b.Mentor사번 else a.멘토_사원코드 end) = mentor1.사원코드 and mentor1.보험사코드 = 'ISR112' and mentor1.해촉일자 ='99991231'
			 left outer join 사원_사용인코드 mp1(nolock)     on (case when isnull(a.MP_사원코드,'') ='' then b.MP사번 else a.MP_사원코드 end)         = mp1.사원코드     and mp1.보험사코드 = 'ISR112' and mp1.해촉일자 ='99991231'

			 --MLK 지사코드 셋팅
             left outer join 점포_원수사등록지사코드 oj(nolock) on b.지점 = oj.점포코드 and oj.보험사코드 = 'ISR112'

			 left outer join 사원마스터 g1(nolock) on a.신청자사원코드 = g1.사원코드 	  
			 left outer join sy_hrcode  hr(nolock) on b.재직상세 = hr.cd_code and hr.cl_code ='HU212'	 	 
			 left outer join sy_hrcode hr2(nolock) on a.입사자_경력여부 = hr2.cd_code and hr2.CL_CODE = 'HU230'	-- 경력구분	
			 left outer join sy_hrcode hr3(nolock) on a.FPTC_구분 = hr3.cd_code and hr3.CL_CODE = 'HU243'	-- FPTC_구분
			-- left outer join ( select Mentor사번, count(*) 멘티인원 from 사원마스터v(nolock) where Mentor사번 is not null  group by Mentor사번)  MT on a.멘토_사원코드 = MT.Mentor사번
			 --left outer join 사원_교육관리 G2(nolock) on a.입사자_사원코드 = G2.사원코드 
	         --     and G2.신청일자 = (select max(신청일자) from 사원_교육관리 where 사원코드 = a.입사자_사원코드)
			 -- left outer join 사원_FP입보관리 FP(nolock) on a.입사자_사원코드 = FP.사원코드 -- and G.심사상태 ='S02' -- 보증보험, 승인건.--20190430 김정기 추가
			  left outer join 사원_FP입보관리 FP(nolock) on a.입사자_사원코드 = FP.사원코드
			                                                 and FP.가입방식 in ('B','C','G','O','P') -- 보증보험..
															 and FP.신청일자 = ( select max(신청일자) from 사원_FP입보관리 where 사원코드 = FP.사원코드 and 가입방식 in ('B','C','G','O','P'))
			 
			 left outer join SY_HRCODE FP2 (nolock) on FP.가입방식 = FP2.CD_CODE and FP2.CL_CODE='IS85' and FP2.STR_RELATION3 ='T' -- 보증보험관련만,--20190430 김정기 추가
			 left outer join 사원_FP입보관리 FP3 (nolock) on a.입사자_사원코드 = FP3.사원코드 AND FP3.가입방식 ='R' -- 분급대상자..
		 where a.위촉예정일 = @위촉예정일
		   and a.승인상태 like isnull(@승인상태,'')+'%'
		   and isnull(a.멘토_사원코드,'') like isnull(@멘토_사원코드,'')+'%'
		   and a.입사자_사원코드 like isnull(@입사자_사원코드,'')+'%'
		   --and isnull(a.위촉예정일,'') like isnull(@위촉예정일,'')+'%'
		   and a.승인상태 not in ('05','06') --거절, 미위촉퇴사는 제외...
         order by a.등록일자 desc	
   
    
   else
   
   
   
      --- 위촉신청서에서 조회시...
		select a.일련번호, a.신청일자, hr2.nm_code as 입사구분,
		       --hr3.nm_code as 교육수료, 
		       --case when isnull(a.등록교육수료일_생보,'') < isnull(a.등록교육수료일_3보,'') then a.등록교육수료일_3보 else a.등록교육수료일_생보 end as 교육수료일,
			   G2.수료여부 as 교육수료,
			   G2.수료일 as 교육수료일,
			   b.본부명,b.지점명,b.팀명,b.사원명, b.사원코드,  
			   a.입사자_주민번호앞+'-'+a.입사자_주민번호뒤 as 주민번호, b.권한명, a.위촉예정일, 
			   sogae.사원명 as 소개자,a.소개자_사원코드,

			   mentor.사원명 as 멘토, mentor.사원코드 as mentor_사원코드,

			   mp.사원명 as MP, mp.사원코드 as MP_사원코드,

			   a.위촉제한_본부승인 as 본부승인결과, a.위촉제한_본부승인일,
			   a.본사승인일, a.승인상태,   a.미결사유 , -- c.nm_code 승인상태명
			   hr.NM_CODE 재직구분, g1.사원명 as 신청사원명,

			   case when isnull(위촉제한_신용리스크,'Y') + 
						 isnull(case when (FP.가입가능여부 = 'T' ) then 'Y' else 'N' end,'N') 
			             + isnull(위촉제한_보험사이동,'Y')+isnull(위촉제한_보험업법위반,'Y')
						 + isnull(위촉제한_직전년도소득,'Y')='NYNNN' 
			        then '' else 'Y' end 위촉제한 ,

			   a.멘티_인원 as 멘티인원, a.생보협회_구분,

			   b1.사용인코드      as 입사자_MLK사번,
			   sogae1.사용인코드  as 소개자_MLK사번,
			   mentor1.사용인코드 as 멘토_MLK사번,
			   mp1.사용인코드     as MP_MLK사번,
			   a.등록교육수료일_생보,
			   a.등록교육수료일_3보,
			   a.시험_생보,
               a.시험_3보,
			   oj.등록지사코드 as MLK지사코드,

			   --20190430 김정기 추가
			   LEFT(B.주민번호,6) AS 생년월일
			   ,A.입사구분 AS 재위촉여부
			   ,case when a.위촉제한_신용리스크   = 'Y' then  'Y'
					  when a.위촉제한_보증보험	   = 'N' then 'Y'
					  when a.위촉제한_보험사이동   = 'Y' then 'Y'
					  when a.위촉제한_보험업법위반 = 'Y' then 'Y'
					  when a.위촉제한_직전년도소득 = 'Y' then 'Y'
				end AS 위촉기준미달여부

			   ,(case when a.위촉제한_신용리스크   = 'Y' then '신용Risk,'   else '' end)
			   +(case when a.위촉제한_보증보험	   = 'N' then '보증보험,'   else '' end)
			   +(case when a.위촉제한_보험사이동   = 'Y' then '보험사이동,' else '' end)
			   +(case when a.위촉제한_보험업법위반 = 'Y' then '보험법위반' else '' end) 
			   +(case when a.위촉제한_직전년도소득 = 'Y' then '직전년도소득' else '' end) AS 위촉기준미달항목
			   --,case when isnull(FP.사원코드,'') <> '' then 'Y' else 'N' end AS 보증보험가입여부
			   , isnull(case when (FP.가입가능여부 = 'T' ) then 'Y' else 'N' end,'N') AS 보증보험가입여부
			   ,case when isnull(FP3.사원코드,'') <> '' then 'Y' else 'N' end AS 분급대상여부
			   , @현재년+'년 '+@현재월+'월 '+@현재일+' 일' AS 현재_년월일  , a.입과월 
			   ,a.FPTC_구분
			   , a.생보협회_등록일 as 생보_등록일

		  from 사원_입사신청서 a
			 inner join 사원마스터v b(nolock) on a.입사자_사원코드 = b.사원코드 
			 inner join F_ORG_TopDown(@직상점포코드) Dept on b.직상점포코드 = Dept.점포코드 
			 left outer join 사원마스터 sogae(nolock) on a.소개자_사원코드 = sogae.사원코드 
			 --left outer join 사원마스터 mentor(nolock) on (case when isnull(a.멘토_사원코드,'') ='' then b.Mentor사번 else a.멘토_사원코드 end) = mentor.사원코드 
			 left outer join 사원마스터 mentor(nolock) on  b.Mentor사번  = mentor.사원코드 

			 left outer join 사원마스터 mp(nolock)     on (case when isnull(a.MP_사원코드,'') ='' then b.MP사번 else a.MP_사원코드 end) = mp.사원코드 
			 -- MLK 사번셋팅
			 left outer join 사원_사용인코드 b1(nolock)      on a.입사자_사원코드 = b1.사원코드      and b1.보험사코드 = 'ISR112'     and isnull(b1.해촉일자,'') in ('','99991231')
			 left outer join 사원_사용인코드 sogae1(nolock)  on a.소개자_사원코드 = sogae1.사원코드  and sogae1.보험사코드 = 'ISR112' and isnull(sogae1.해촉일자,'') in ('','99991231')

			 left outer join 사원_사용인코드 mentor1(nolock) on (case when isnull(a.멘토_사원코드,'') ='' then b.Mentor사번 else a.멘토_사원코드 end) = mentor1.사원코드 and mentor1.보험사코드 = 'ISR112' and isnull(mentor1.해촉일자,'') in ('','99991231')
			 left outer join 사원_사용인코드 mp1(nolock)     on (case when isnull(a.MP_사원코드,'') ='' then b.MP사번 else a.MP_사원코드 end)         = mp1.사원코드     and mp1.보험사코드 = 'ISR112' and isnull(mp1.해촉일자,'') in ('','99991231')

			 --MLK 지사코드 셋팅
             left outer join 점포_원수사등록지사코드 oj(nolock) on b.지점 = oj.점포코드 and oj.보험사코드 = 'ISR112'

			 left outer join 사원마스터 g1(nolock) on a.신청자사원코드 = g1.사원코드 	  
			 left outer join sy_hrcode  hr(nolock) on b.재직상세 = hr.cd_code and hr.cl_code ='HU212'	 	 
			 left outer join sy_hrcode hr2(nolock) on a.입사자_경력여부 = hr2.cd_code and hr2.CL_CODE = 'HU230'	-- 경력구분	
			 left outer join sy_hrcode hr3(nolock) on a.FPTC_구분 = hr3.cd_code and hr3.CL_CODE = 'HU230'	-- FPTC_구분
			-- left outer join ( select Mentor사번, count(*) 멘티인원 from 사원마스터v(nolock) where Mentor사번 is not null  group by Mentor사번)  MT on a.멘토_사원코드 = MT.Mentor사번
			left outer join 사원_교육관리 G2(nolock) on a.입사자_사원코드 = G2.사원코드 and a.FPTC_구분 = G2.교육구분  
	               and G2.신청일자 = (select max(신청일자) from 사원_교육관리 where 사원코드 = a.입사자_사원코드 and 교육구분 =  a.FPTC_구분)

			 left outer join (select  사원코드, 'T' 가입가능여부  from  사원_FP입보관리 FP(nolock) where  -- FP.사원코드 = '002385'
			                                                   FP.가입방식 in ('B','C','G','O','P') and 가입가능여부 ='T' group by 사원코드 having count(*) > 0) FP on  a.입사자_사원코드 = FP.사원코드 
			 
			  -- and G.심사상태 ='S02' -- 보증보험, 승인건.--20190430 김정기 추가

			 -- left outer join SY_HRCODE FP2 (nolock) on FP.가입방식 = FP2.CD_CODE and FP2.CL_CODE='IS85' and FP2.STR_RELATION3 ='T' -- 보증보험관련만,--20190430 김정기 추가
			 
			 left outer join 사원_FP입보관리 FP3 (nolock) on a.입사자_사원코드 = FP3.사원코드 AND FP3.가입방식 ='R' -- 분급대상자..
		 where (case when @조회일자구분 = 'A' then a.신청일자 else a.위촉예정일 end) between @조회시작일 and @조회종료일
		    and a.승인상태 like isnull(@승인상태,'')+'%'
		    and isnull(a.멘토_사원코드,'') like isnull(@멘토_사원코드,'')+'%'
		    and a.입사자_사원코드  like isnull(@입사자_사원코드,'')+'%'
		    --and isnull(a.위촉예정일,'') like isnull(@위촉예정일,'')+'%'
		   and a.승인상태 not in ('06') -- 미위촉퇴사는 제외...
         order by a.등록일자 desc
		  

   end
else begin   -- 일련번호를 가지고 상세 조회

     select   a.일련번호
            , a.신청일자
            , a.입사구분
            , a.신청자사원코드
            , a.입사자_직상점포코드
            , a.입사자_성명
            , a.입사자_사원코드
            , a.입사자_주민번호앞
            , a.입사자_주민번호뒤
            , a.입사자_경력여부
            , a.입사자_생보경력
            , a.입사자_손보경력
            , a.입사자_전직장소득
            , a.입사자_전직장
            , a.입사자_직급
            --, a.입사자_직책
			, hu.직책코드_new as 입사자_직책
            , a.입사자_우편번호
            , a.입사자_주소
            , a.입사자_주소상세
            , a.입사자_휴대폰1
            , a.입사자_휴대폰2
            , a.입사자_휴대폰3
            , a.입사자_이메일
            , a.입사자_은행코드
            , isnull(a.입사자_예금주,입사자_성명) as 입사자_예금주
            , a.입사자_계좌번호
            , a.입사자_출신회사
            , a.입사자_국적
            , a.입사자_외국인여부
            , a.입사자_체류코드
            , a.입사자_장애인여부
            , a.입사자_결혼여부
            , a.소개자_사원코드
            , M.사원코드  as 멘토_사원코드
			, a.멘티_인원 as 멘티인원
            , P.사원코드  as MP_사원코드
            , a.위촉제한_신용리스크
            , --isnull(a.위촉제한_보증보험, 
			   -- case when G.심사상태 = 'S02' then 'Y' else 'N' end ) as 위촉제한_보증보험
			   case when (G.가입가능여부 = 'T' ) then 'Y' else 'N' end  as 위촉제한_보증보험
            , a.위촉제한_보험사이동
            , a.위촉제한_보험업법위반
            , a.위촉제한_직전년도소득
            , a.위촉제한_본부승인
            , a.위촉제한_본부승인일
            , a.특별위촉여부
            , a.FPTC_구분
            , G2.입과일 as FPTC_입과일
            , G2.수료일 as FPTC_수료일
            , G2.수료여부 as FPTC_수료여부

            , a.인터뷰일자
            , a.인터뷰결과
            , a.위촉예정일
            , a.시험_생보
            , a.시험_3보
            , a.시험_손보
            , a.등록교육수료일_생보
			, a.등록교육수료일_3보
			, a.등록교육수료일_손보
            , a.생보협회_구분
            , a.생보협회_등록일
            , a.손보협회_구분
            , a.손보협회_등록일
            , a.변액합격일
            , a.변액합격번호
            , a.본사승인사원코드
            , a.본사승인일
            , a.승인상태
            , a.미결사유
            , a.비고
			, a.본부승인_파일명
			, a.본부승인_파일경로
            , a.위촉내신서출력일
            , a.위촉서류_일련번호
            , a.위촉서류파일명
            , a.위촉서류_파일경로
            , a.입사지원서
            , a.면접평가표
            , a.학력증명서
            , a.경력증명서
            , a.원천증명서
            , a.수당지급확인서
            , a.협회경력사항
            , a.유경력협회모집
            , a.보험연수교육이수
            , a.주민등록등본
            , a.개인정보동의서
			, isnull(a.신용정보동의여부,'Y') as 신용정보동의여부 
			, a.신용정보동의일자
            , a.설계사자격시험
            , a.통장사본
            , a.위촉계약서
            , a.윤리서약서
            , a.보험영업지침
            , a.수당교육이수
            , a.가족개인정보동의서
			, isnull(a.미위촉퇴사적용일자,'') 미위촉퇴사적용일자
            , a.등록사원코드
            , a.등록일자
            , a.수정사원코드
            , a.수정일자 ,
	        b.사원명 소개자명, b.소속조직명 as 소개자_조직명,

	        M.사원명 as 멘토명, M.소속조직명 as 멘토_조직명,
			P.사원명 as MP명, P.소속조직명 as MP_조직명,

			hu.본부, hu.지점,hu.팀  , isnull(hu.재직상세,'108') as 입사자_재직상세,
			hu.재직구분,
			isnull(a.입과월,'') 입과월
	   from 사원_입사신청서 a
	   left outer join 사원마스터v hu(nolock) on a.입사자_사원코드 = hu.사원코드
	   left outer join 사원마스터v b(nolock) on a.소개자_사원코드 = b.사원코드 
	   --left outer join 사원마스터v M(nolock) on (case when isnull(a.멘토_사원코드,'') ='' then hu.Mentor사번 else a.멘토_사원코드 end) = M.사원코드
	   left outer join 사원마스터v M(nolock) on  hu.Mentor사번   = M.사원코드

	   left outer join 사원마스터v P(nolock) on (case when isnull(a.MP_사원코드,'')   ='' then hu.MP사번 else a.MP_사원코드 end) = P.사원코드	   
	  -- left outer join 사원_FP입보관리 G(nolock) on a.입사자_사원코드 = G.사원코드 -- and G.심사상태 ='S02' -- 보증보험, 승인건.
	    left outer join 사원_FP입보관리 G(nolock) on a.입사자_사원코드 = G.사원코드
			                                                 and G.가입방식 in ('B','C','G','O','P') -- 보증보험..
															 and G.신청일자 = ( select max(신청일자) from 사원_FP입보관리 where 사원코드 = G.사원코드 and 가입방식 in ('B','C','G','O','P'))
			 
	   left outer join 사원_교육관리  G2(nolock) on a.입사자_사원코드 = G2.사원코드 
	              and G2.신청일자 = (select max(신청일자) from 사원_교육관리 where 사원코드 = a.입사자_사원코드)
	  where a.일련번호 = @일련번호  
   end 
    