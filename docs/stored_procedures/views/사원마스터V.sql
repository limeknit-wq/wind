






 
CREATE VIEW [dbo].[사원마스터V]
AS
  select  a.사원코드 
		 ,a.주민번호 
		 ,a.사원명 
		 ,a.사원명_한자 
		 ,a.사원명_영문 ,

		 b.회사코드,b.회사명,
		 a.직상점포,
		 b.직상점포코드,

		 '' as 채널, '' 채널명,
		 b.사업단,b.사업단명,
		 b.본부,b.본부명,b.단축본부명,
		 --b.사업단,b.사업단명,
		 b.지점,b.지점명,
		 b.센터,b.센터명,
		 b.팀,b.팀명,

		 /*
		 b.채널,b.채널명,
		 b.본부,b.본부명,b.단축본부명,
		 b.사업단,b.사업단명,
		 b.지사,b.지사명,
		 b.지점,b.지점명,
		 b.팀,b.팀명,*/
		 '' 점포코드01, '' 점포명01,
		 '' 점포코드02, '' 점포명02,
		 '' 점포코드03, '' 점포명03,
		 '' 점포코드04, '' 점포명04, 
		        (case when isnull(b.사업단명,'')='' then ''  else case when isnull(b.본부명,'')=''   then b.사업단명   else b.사업단명+'>'   end  end)
			  + (case when isnull(b.본부명,'')=''   then '' else case when isnull(b.지점명,''  )='' then b.본부명+'>'   else b.본부명+'>'   end end) 
			  + (case when isnull(b.지점명,'')=''   then '' else case when isnull(b.센터명,'')=''   then b.지점명   else b.지점명+'>'   end end)
			  + (case when isnull(b.센터명,'')=''   then '' else case when isnull(b.팀명,'')=''     then isnull(b.센터명,'')   else isnull(b.센터명,'')+'>'   end end)
			  + (case when isnull(b.팀명,  '')=''   then '' else case when isnull(b.점포명01,'')='' then b.팀명     else b.팀명+'>'     end end) as 소속조직명,  
          
		 isnull(dbo.UFN_GET_NMCODE('IS10', a.직책코드),'') 직책, a.직책코드 as NM_JOBRES,

		 a.직책코드 as 직급코드_new,
		 isnull(dbo.UFN_GET_NMCODE('IS10', a.직책코드),'') as 직급명_new,
		 c.CD_AUTHORITY as 직책코드_new ,	
		 D.권한명 as 직책명_new,

		 c.ID_USER AS ID_USER,
		 c.CD_AUTHORITY as 권한코드 ,	
		 D.권한명,	
		 a.입사구분,  
		 --isnull((case when c.CD_ORG_AUTHORITY is null or c.CD_ORG_AUTHORITY = '' then D.조직권한레벨 else c.CD_ORG_AUTHORITY end),99) as 조직권한코드,
		 -- datediff(m,a.입사일자, case when isdate(a.퇴직일자) = 0 then convert(varchar(10),getdate(),112)  else  
		 --                          (case when a.퇴직일자 > convert(varchar(8),getdate(),112) then convert(varchar(8),getdate(),112) else a.퇴직일자 end) 
		--		                 end)+1 차월수  ,
		 
		 isnull(c.CD_ORG_AUTHORITY,'99') as 조직권한코드,
		  D.조직권한 as 조직권한명,
		 convert(int,isnull(c.CD_ORG_AUTHORITY,'99')) as 조직권한레벨,		


		 case when a.재직구분 in ('001','100') then '재직' else '퇴직' end as 재직여부    -- hu202 => 001:위촉,002:해촉,  100:재직, 101:퇴직      
		 ,a.성별 
		 ,a.사진 
		 ,a.출신회사 
		 ,a.입사일자  
		 ,a.위촉일자
		, a.퇴직일자
		, a.해촉일자
		, a.사원구분
		, isnull(dbo.UFN_GET_NMCODE('HU201', a.사원구분),'') as 사원구분명
		, a.재직구분
		, isnull(dbo.UFN_GET_NMCODE('HU202', a.재직구분),'') as 재직구분명
		, a.재직상세 

		, a.생보사
		, a.생보사자격
		, a.손보사
		, a.손보사자격 
		, a.제3보자격 
        , a.변액자격
        , a.변액번호
        , a.변액일자
		, a.변액자격증종류 
		, a.MLK사번
		, a.시드
		, a.특별위촉여부 

		 ,a.사대보험가입일 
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
		 --,a.계좌번호 
		 --,a.은행 
		-- ,a.예금주 
		 --,a.퇴직여부 
		 , case when a.재직구분 in ('002','101') then 'T' else 'F' end as 퇴직여부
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
		 ,a.소속지점협회코드
		 ,a.교육이수여부 
		 ,a.생보모집정지대상 
		 ,a.손보모집정지대상 
		  
		 , 직책위임월 as 최종조직변경일  -- isnull(a.최종조직변경일,b.시작년월) 최종조직변경일 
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
	     ,f.수수료지사장여부
		 ,f.내근여부  , f.연차
		 ,f.소득구분_근로소득, f.소득구분_기타소득, f.소득구분_사업소득, f.소득구분_입력항목
		 
		 ,'' 사업단장사번, '' 사업단장명 -- 2019.12.23 김정기추가(메가 사업단 추가) --공통코드 : HU236 
		 ,'' 본부장사번,   '' 본부장명
		 ,'' 지점장사번,   '' 지점장명 
		 ,'' 센터장사번,   '' 센터장명
		 ,'' 팀장사번,     '' 팀장성명 

		 ,'' Mentor사번, '' Mentor성명 
		 , A.사원아이디  

			,   case when isdate(a.위촉일자) = 0 then 0
				  else 
			                  datediff(m,a.위촉일자, case when a.해촉일자 is null or a.해촉일자 ='' then convert(varchar(10),getdate(),112)  else  
		                            (case when a.해촉일자 > convert(varchar(10),getdate(),112) then convert(varchar(10),getdate(),112) else a.해촉일자 end) 
				              end)+1 
			    end as  위촉차월수 
			, case when isdate(ISNULL(a.퇴직일자,a.해촉일자)) = 0 then 0
				  else 
			                  datediff(m,ISNULL(a.퇴직일자,a.해촉일자), convert(varchar(10),getdate(),112))
		                      +1 
			    end as  해촉차월수 
			, b.직책위임월
		    , A.유치자코드 	
			, ISNULL(B01.사원명,'') AS 유치자명

 			, ISNULL(f.영업게시일,'') AS 영업게시일
			, ISNULL(f.지급방법,'')   AS 지급방법
			, ISNULL(f.적립비율,0)    AS 적립비율
									
            , A.수수료등급, B02.등급명 AS 수수료등급명, B02.지급율 AS 수수료지급율, B02.지급기준 AS 수수료지급기준
			, A.자동차등급, B03.등급명 AS 자동차등급명, B03.지급율 AS 자동차지급율, B03.지급기준 AS 자동차지급기준
			, A.일반등급,   B04.등급명 AS 일반등급명,   B04.지급율 AS 일반지급율,   B04.지급기준 AS 일반지급기준
			, A.적립등급,   B05.등급명 AS 적립등급명,   B05.적립율 AS 적립율,       B05.지급기준 AS 적립기준
            , A.유지등급,   B06.등급명 AS 유지등급명,   B06.지급율 AS 유지지급율,   B06.지급기준 AS 유지지급기준
			, A.손보등급,   B07.등급명 AS 손보등급명,   B07.지급율 AS 손보지급율,   B07.지급기준 AS 손보지급기준
			, A.손보유지등급, B08.등급명 AS 손보유지등급명, B08.지급율 AS 손보유지지급율, B08.지급기준 AS 손보유지지급기준			
			, A.실제생일
		
		 -- , c.YN_MULTI as 멀티권한여부

    from 사원마스터 as a (nolock) -- 사원마스터  
         inner join 사원점포변경이력_시점별V as b (nolock) on a.사원코드 = b.사원코드    -- 사원조직변경이력 			 
	     left outer join 사원_상세1 f(nolock) on a.사원코드 = f.사원코드  	 		 
	     left outer join 사원_상세2 e(nolock) on a.사원코드 = e.사원코드  	 
		 left outer join SY_SYSUSER as c(nolock) on a.사원코드 = c.NO_EMP and c.yn_one ='T' -- 시스템권한..,대표권한 = 'T' 
		 LEFT OUTER JOIN SY_권한관리V AS D(NOLOCK) ON isnull(c.CD_AUTHORITY,'') <> '' and  c.CD_AUTHORITY = D.권한코드   -- 권한관리...		
		 --left outer join 사원_팀장등급_변경이력 as E(nolock) on a.사원코드 = E.사원코드 and CONVERT(varchar(6),getdate(),112) between E.시작일자 and E.종료일자 
		 --left outer join 점포_수수료지사장이력 SA(nolock) on b.채널 = SA.점포코드 and  CONVERT(varchar(8),getdate(),112) between SA.시작년월 and SA.종료년월 and SA.구분 = 'SA' 
		 --left outer join 점포_수수료지사장이력 RM(nolock) on b.본부 = RM.점포코드 and  CONVERT(varchar(8),getdate(),112) between RM.시작년월 and RM.종료년월 and RM.구분 = 'EP'
		 --left outer join 점포_수수료지사장이력 MP(nolock) on b.지점 = MP.점포코드 and  CONVERT(varchar(8),getdate(),112) between MP.시작년월 and MP.종료년월 and MP.구분 = 'MP'
		 --left outer join 점포_수수료지사장이력 CT(nolock) on b.센터 = CT.점포코드 and  CONVERT(varchar(8),getdate(),112) between CT.시작년월 and CT.종료년월 and CT.구분 = 'CT'
		 --left outer join 점포_수수료지사장이력 MT(nolock) on b.팀   = MT.점포코드 and  CONVERT(varchar(8),getdate(),112) between MT.시작년월 and MT.종료년월 and MT.구분 = 'MT'

		 LEFT OUTER JOIN 사원마스터	AS B01 (NOLOCK)	ON A.유치자코드	= B01.사원코드
		 LEFT OUTER JOIN 수수료등급	AS B02 (NOLOCK)	ON A.수수료등급	= B02.수수료등급


		 LEFT OUTER JOIN 자동차등급	AS B03 (NOLOCK) ON A.자동차등급	= B03.자동차등급
		 LEFT OUTER JOIN 일반등급	AS B04 (NOLOCK)	ON A.일반등급   = B04.일반등급
		 LEFT OUTER JOIN 적립등급	AS B05 (NOLOCK)	ON A.적립등급   = B05.적립등급
		 LEFT OUTER JOIN 유지등급	AS B06 (NOLOCK) ON A.유지등급   = B06.유지등급
		 LEFT OUTER JOIN 수수료등급	AS B07 (NOLOCK)	ON A.손보등급   = B07.수수료등급
		 LEFT OUTER JOIN 유지등급	AS B08 (NOLOCK)	ON A.손보유지등급 = B08.유지등급
   where CONVERT(varchar(8),getdate(),112) between b.시작년월 and b.종료년월  
  
   


