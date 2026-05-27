















 
CREATE VIEW [dbo].[사원마스터V_상세]
AS
  select  a.사원코드 
		 ,a.주민번호 
		 ,a.사원명 
		 ,a.사원명_한자 
		 ,a.사원명_영문 ,

		 b.회사코드,b.회사명,
		 a.직상점포,
		 b.직상점포코드,
		 b.사업단,b.사업단명,
		 b.본부,b.본부명,b.단축본부명,
		 -- b.사업단,b.사업단명,
		 --b.지사,b.지사명,
		 b.지점,b.지점명,
		 b.센터,b.센터명,
		 b.팀,b.팀명,
		 '' 점포코드01, '' 점포명01,
		 '' 점포코드02, '' 점포명02,
		 '' 점포코드03, '' 점포명03,
		 '' 점포코드04, '' 점포명04, 
		       (case when isnull(b.사업단명,'')='' then ''  else case when isnull(b.본부명,'')=''   then b.사업단명   else b.사업단명+'>'   end  end)
			  + (case when isnull(b.본부명,'')=''   then '' else case when isnull(b.지점명,''  )='' then b.본부명+'>'   else b.본부명+'>'   end end) 
			  + (case when isnull(b.지점명,'')=''   then '' else case when isnull(b.센터명,'')=''   then b.지점명   else b.지점명+'>'   end end)
			  + (case when isnull(b.센터명,'')=''   then '' else case when isnull(b.팀명,'')=''     then b.센터명   else b.센터명+'>'   end end)
			  + (case when isnull(b.팀명,  '')=''   then '' else case when isnull(b.점포명01,'')='' then b.팀명     else b.팀명+'>'     end end) as 소속조직명,
          
		 isnull(dbo.UFN_GET_NMCODE('IS10', a.직책코드),'') 직책,a.직책코드 as NM_JOBRES,
		 c.ID_USER AS ID_USER,
		 c.CD_AUTHORITY as 권한코드 ,	
		 c.YN_USE,
		 D.권한명,	  
		 --isnull((case when c.CD_ORG_AUTHORITY is null or c.CD_ORG_AUTHORITY = '' then D.조직권한레벨 else c.CD_ORG_AUTHORITY end),99) as 조직권한코드,
		 isnull(c.CD_ORG_AUTHORITY,'99') as 조직권한코드,
		  D.조직권한 as 조직권한명,
		 convert(int,isnull(c.CD_ORG_AUTHORITY,'99')) as 조직권한레벨,		
		 case when a.퇴직여부='F' then '재직' else '퇴직' end as 재직여부 
		 ,isnull(dbo.UFN_GET_NMCODE('HU202', a.재직구분),'') as 재직구분명         
		 ,a.성별 
		 ,a.사진 
		 ,a.출신회사 
		 ,case when a.입사일자='' then NULL else a.입사일자 end 입사일자  
		 ,case when a.위촉일자='' then NULL else a.위촉일자 end 위촉일자
		, case when a.퇴직일자='' then NULL else a.퇴직일자 end 퇴직일자
		, case when a.해촉일자='' then NULL else a.해촉일자 end 해촉일자 
		, a.사원구분
		, a.재직구분
		, a.재직상세
		, a.입사구분
		, a.생보사
		, a.생보사자격
		, a.손보사
		, a.손보사자격
		, a.제3보자격 
		, a.변액자격
		, a.변액번호
		, a.변액일자
		, a.변액자격증종류
		 --,a.사대보험가입일 
		 ,a.이메일 
		 ,a.주민등록지주소1 
		 ,a.주민등록지주소2 
		 ,a.주민등록지우편번호 
		 ,a.현주소1 
		 ,a.현주소2 
		 ,a.현주소우편번호 
		 ,a.전화번호 
		 ,a.휴대폰1+a.휴대폰2+a.휴대폰3 as 휴대폰
		 ,a.휴대폰1
		 ,a.휴대폰2
		 ,a.휴대폰3 
		 ,b.점포코드 , b.점포명
		 ,a.직위코드 
		 ,a.직책코드 
		 ,a.직무코드 
		 ,a.직군코드 
		 ,a.직책코드 as 직급코드_new 
		 ,c.CD_AUTHORITY as 직책코드_new  	
		 ,K.계좌번호 
		 ,K.은행코드 AS 은행 
		 ,K.예금주 
		 ,K.비고 AS 계좌비고
		 ,a.퇴직여부  
		 ,a.계약시작일자 
		 ,a.계약종료일자 
		 ,a.외국인여부 
		 ,a.국적 
		 ,a.정산대상 
		 ,a.분급대상여부 
		 ,a.활동여부 
		 ,	case when	ISNULL(e.생보협회등록일자,'')='' AND ISNULL(e.손보협회등록일자,'')=''  --둘다빈값
			THEN 'N'
			WHEN (ISNULL(e.생보협회등록일자,'')<>'' AND ISNULL(e.생보협회말소일자,'')<>'' AND e.생보협회말소일자 < CONVERT(VARCHAR(8),GETDATE(),112))
				AND (ISNULL(e.손보협회등록일자,'')<>'' AND ISNULL(e.손보협회말소일자,'')<>'' AND e.손보협회말소일자 < CONVERT(VARCHAR(8),GETDATE(),112))-- 말소일자 존재 / 현재날짜기준 말소됐으면 N
			THEN 'N'
			ELSE 'Y'
			END AS 협회등록상태			
			
	--	 ,a.협회등록상태
		 ,a.협회고유번호  
		 ,a.교육이수여부 
		 ,a.생보모집정지대상 
		 ,a.손보모집정지대상 
		 ,a.비고  
		 ,b.시작년월 as 최종조직변경일 
		 ,a.도입자사원코드 
		 ,a.도입자수수료지급여부 
		 ,a.수수료대상여부 
		 --,E.팀장등급
		 --,E.시작일자 as 팀장등급적용년월
		 ,a.고유번호 
		 ,a.논리삭제여부 
		 ,a.삭제사유 
		 ,a.시드
		 ,a.특별위촉여부
		 ,a.과거조직코드 
		 ,a.과거점포코드 
		 ,a.자동퇴사처리일
		 ,a.등록사원코드 
		 ,a.등록일자 
		 ,a.수정사원코드 
		 ,a.수정일자 
		 ,b.시작년월,b.종료년월,b.변경일자,b.변경사유 
		 ,f.내근여부, f.결혼여부,f.장애등급, f.장애인여부,f.외국인_체류코드
		 ,f.사대보험가입여부
		 ,f.사대보험가입일자
		 ,f.특수형태근로자산재
		 ,f.개명여부 
		 ,f.개명전_사원명
		 ,f.소득구분_근로소득
		 ,f.소득구분_사업소득
		 ,f.소득구분_기타소득
		 ,f.소득구분_입력항목 

		 ,'' as 영업정지시작일, '' as 영업정지종료일 
		 
		 , 'N' as spinoff 
		
		 , b.직책위임월
		 , a.사원아이디 
		 , e.생보협회경력여부
		 , e.손보협회경력여부
		 , e.생보협회등록일자
		 , e.손보협회등록일자
		 , e.생보협회말소일자
		 , e.손보협회말소일자
		 , e.생보자격구분
		 , e.손보자격구분
		 , e.생보협회보험사
		 , e.손보협회보험사
		 , e.생보교육이수여부, e.생보교육시작일자, e.생보교육종료일자, e.손보교육이수여부, e.손보교육시작일자,e.손보교육종료일자
		 --, a.소속지점협회코드
		 ,	CASE WHEN ISNULL(A.소속지점협회코드,'') = '' THEN H.협회지점번호
			ELSE A.소속지점협회코드
			END AS 협회지점번호
		 ,	CASE
			WHEN ISNULL(A.소속지점협회코드,'')  = '' THEN H.협회신고명
			WHEN ISNULL(A.소속지점협회코드,'') <> '' AND ISNULL(I.협회신고명,'') = '' THEN b.지점명
			ELSE I.협회신고명
			END AS 협회신고명 -- 2023-02-14 이상협 : 협회코드 NOT NULL 인데 신고명이 NULL인 경우 지점명+(폐쇄)처리. +(폐쇄) 처리하니 2중첩되어 삭제.
		 , J.사원명 AS 도입자사원명
		 , f.영업게시일
		 , L.점포명_풀네임 AS 점포명_영문명
		 , f.생년월일
		 , a.소속지점협회코드
    from 사원마스터 as a (nolock) -- 사원마스터   
         inner join 사원점포변경이력_시점별V as b (nolock) on a.사원코드 = b.사원코드    -- 사원조직변경이력 		 
		 left outer join SY_SYSUSER as c(nolock) on a.사원코드 = c.NO_EMP and c.yn_one ='T' -- 시스템권한..,대표권한 = 'T' 
		 LEFT OUTER JOIN SY_권한관리V AS D(NOLOCK) ON isnull(c.CD_AUTHORITY,'') <> '' and  c.CD_AUTHORITY = D.권한코드   -- 권한관리...
		 --left outer join 사원_팀장등급_변경이력 as E(nolock) on a.사원코드 = E.사원코드 and CONVERT(varchar(6),getdate(),112) between E.시작일자 and E.종료일자  
		
		  left outer join 사원_상세1 f(nolock) on a.사원코드 = f.사원코드
		  left outer join 사원_상세2 e(nolock) on a.사원코드 = e.사원코드
		  INNER JOIN 사원마스터V h1 (nolock) ON h1.사원코드 = a.사원코드
		   LEFT OUTER JOIN 점포마스터V L (nolock) ON h1.사업단 = L.점포코드
		  LEFT OUTER JOIN 점포마스터V h (nolock) ON h1.지점 = h.점포코드 and h.협회등록유무 = 'T'
		  -- LEFT OUTER JOIN 점포마스터V i (nolock) ON i.협회지점번호 = a.소속지점협회코드 
          LEFT OUTER JOIN 점포마스터V i (nolock) ON i.협회지점번호 = a.소속지점협회코드 and i.협회지점번호 <> '' and i.사용여부 = 'T' -- 2023-02-03 비입력건 수정 -- 2023-02-14 이상협 : 사용여부T 조건 추가(중복건 제외)
		  left outer join 사원마스터 J(nolock) on a.도입자사원코드 = J.사원코드
		  LEFT OUTER JOIN 사원_계좌정보 K (nolock) on a.사원코드 = K.사원코드 AND K.종료일자 = '99991231'
	

		 -- left outer join 사원_활동중지관리 g(nolock) on a.사원코드 = g.사원코드 and g.승인상태 ='02' and CONVERT(varchar(8),getdate(),112) between g.활동중지시작일 and g.활동중지종료일 
	     -- left outer join 
		--		사원_제재이력관리 j1(nolock)   on	a.사원코드 = j1.사원코드
		   --       and	CONVERT(varchar(8),getdate(),112) between 정지시작일 AND 정지종료일 and 영윤위제재양정항목 in ('03','04','08') AND j1.최종여부 = 'Y' --20190705 김정기 최종여부추가
		 	 
   where CONVERT(varchar(8),getdate(),112) between b.시작년월 and b.종료년월  

