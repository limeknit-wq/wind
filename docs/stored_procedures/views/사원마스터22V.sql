
create VIEW [dbo].[사원마스터22V]
AS
  select  a.사원코드 
		 ,a.주민번호 
		 ,a.사원명 
		 ,a.사원명_한자 
		 ,a.사원명_영문 ,

		 b.회사코드,b.회사명,
		 a.직상점포,
		 b.직상점포코드,
		 b.채널,b.채널명,
		 b.본부,b.본부명,b.단축본부명,
		 b.사업단,b.사업단명,
		 b.지사,b.지사명,
		 b.지점,b.지점명,
		 b.팀,b.팀명,
		 b.점포코드01,b.점포명01,
		 b.점포코드02,b.점포명02,
		 b.점포코드03,b.점포명03,
		 b.점포코드04,b.점포명04,
		        (case when isnull(b.채널명,'')=''   then '' else case when isnull(b.본부명,'')=''   then b.채널명   else b.채널명+'>'   end end)
			  + (case when isnull(b.본부명,'')=''   then '' else case when isnull(b.사업단명,'')='' then b.단축본부명+'>'   else b.단축본부명+'>'   end end)
			  + (case when isnull(b.사업단명,'')='' then '' else case when isnull(b.지사명,'')=''   then b.사업단명 else b.사업단명+'>' end end)
			  + (case when isnull(b.지사명,'')=''   then '' else case when isnull(b.지점명,'')=''   then b.지사명   else b.지사명+'>'   end end)
			  + (case when isnull(b.지점명,'')=''   then '' else case when isnull(b.팀명,'')=''     then b.지점명   else b.지점명+'>'   end end)
			  + (case when isnull(b.팀명,  '')=''   then '' else case when isnull(b.점포명01,'')='' then b.팀명     else b.팀명+'>'     end end)
			  + (case when isnull(b.점포명01,'')='' then '' else case when isnull(b.점포명02,'')='' then b.점포명01 else b.점포명01+'>' end end)
			  + (case when isnull(b.점포명02,'')='' then '' else case when isnull(b.점포명03,'')='' then b.점포명02 else b.점포명02+'>' end end)
			  + (case when isnull(b.점포명03,'')='' then '' else case when isnull(b.점포명04,'')='' then b.점포명03 else b.점포명03+'>' end end)
			  + (case when isnull(b.점포명04,'')='' then '' else b.점포명04 end) as 소속조직명,
          
		 isnull(dbo.UFN_GET_NMCODE('IS10', a.직책코드),'') 직책,a.직책코드 as NM_JOBRES,
		 c.ID_USER AS ID_USER,
		 c.CD_AUTHORITY as 권한코드 ,	
		 D.권한명,	  
		 --isnull((case when c.CD_ORG_AUTHORITY is null or c.CD_ORG_AUTHORITY = '' then D.조직권한레벨 else c.CD_ORG_AUTHORITY end),99) as 조직권한코드,
		 isnull(c.CD_ORG_AUTHORITY,'99') as 조직권한코드,
		  D.조직권한 as 조직권한명,
		 convert(int,isnull(c.CD_ORG_AUTHORITY,'99')) as 조직권한레벨,		
		 case when (퇴직여부='F') then '재직' else '퇴직' end as 재직여부          
		 ,a.성별 
		 ,a.사진 
		 ,a.출신회사 
		 ,a.입사일자  
		 ,a.위촉일자
		, a.퇴직일자
		, a.해촉일자
		, a.사원구분
		, a.재직구분
		, isnull(dbo.UFN_GET_NMCODE('HU202', a.재직구분),'') as 재직구분명
		, a.생보사
		, a.생보사자격
		, a.손보사
		, a.손보사자격 
        , a.변액자격
        , a.변액번호
        , a.변액일자 

		 ,a.사대보험가입일 
		 ,a.이메일 
		 ,a.주민등록지주소1 
		 ,a.주민등록지주소2 
		 ,a.주민등록지우편번호 
		 ,a.현주소1 
		 ,a.현주소2 
		 ,a.현주소우편번호 
		 ,a.전화번호 
		 ,a.휴대폰 
		 ,b.점포코드 , b.점포명
		 ,a.직위코드 
		 ,a.직책코드 
		 ,a.직무코드 
		 ,a.직군코드 
		 ,a.계좌번호 
		 ,a.은행 
		 ,a.예금주 
		 ,a.퇴직여부  
		 ,a.계약시작일자 
		 ,a.계약종료일자 
		 ,a.외국인여부 
		 ,a.국적 
		 ,a.정산대상 
		 ,a.분급대상여부 
		 ,a.활동여부 
		 ,a.협회등록상태
		 ,a.협회고유번호  
		 ,a.교육이수여부 
		 ,a.생보모집정지대상 
		 ,a.손보모집정지대상 
		  
		 ,isnull(a.최종조직변경일,b.시작년월) 최종조직변경일 
		 ,a.도입자사원코드 
		 ,a.도입자수수료지급여부 
		 ,a.수수료대상여부 
		 --,E.팀장등급
		 --,E.시작일자 as 팀장등급적용년월
		 ,a.고유번호 
		 ,a.논리삭제여부 
		 ,a.삭제사유 
		 ,a.과거조직코드 
		 ,a.과거점포코드 
		 ,a.자동퇴사처리일
		 ,a.등록사원코드 
		 ,a.등록일자 
		 ,a.수정사원코드 
		 ,a.수정일자 
		 ,b.시작년월,b.종료년월,b.변경일자,b.변경사유
	 	 --,f.수수료지사장여부
    from 사원마스터 as a (nolock) -- 사원마스터   
         inner join 사원점포변경이력_시점별V as b (nolock) on a.사원코드 = b.사원코드    -- 사원조직변경이력 		 
		 left outer join SY_SYSUSER as c(nolock) on a.사원코드 = c.NO_EMP and c.yn_one ='T' -- 시스템권한..,대표권한 = 'T' 
		 LEFT OUTER JOIN SY_권한관리V AS D(NOLOCK) ON isnull(c.CD_AUTHORITY,'') <> '' and  c.CD_AUTHORITY = D.권한코드   -- 권한관리...
		 -- left outer join 사원_상세1 f(nolock) on a.사원코드 = b.사원코드 
		 --left outer join 사원_팀장등급_변경이력 as E(nolock) on a.사원코드 = E.사원코드 and CONVERT(varchar(6),getdate(),112) between E.시작일자 and E.종료일자  
   where CONVERT(varchar(8),getdate(),112) between b.시작년월 and b.종료년월  


    



