




 CREATE view [dbo].[사원_신계약입력정지v] 
 as
   select   적용년월
			, a.사원코드
			, hu.사원명 
			, hu.본부명
			, hu.지점명
			, hu.직책
			, hu.권한명
			, b.사용인코드
			, case when convert(varchar(8),getdate(),112) >= 입력정지_시작일자 and convert(varchar(8),getdate(),112) <= 입력정지_종료일자  
			       then 'Y' 
				   else 'N'
				   end 입력정지상태
			--, CASE WHEN ISNULL(입력해지_적용일자,'') = ''
			--	   THEN (CASE WHEN CONVERT(VARCHAR(8),GETDATE(),112) >= 입력정지_시작일자 AND CONVERT(VARCHAR(8),GETDATE(),112) <= 입력정지_종료일자 THEN 'Y' ELSE 'N' END)
			--	   ELSE (CASE WHEN CONVERT(VARCHAR(8),GETDATE(),112) <= 입력해지_적용일자 THEN 'Y' ELSE 'N' END)
			--	   END AS  입력정지상태 -- 2019.06.14 김정기 변경
			, 유지율
			, 유지율1
			, 유지율2
			, 미환수수당
			, 영윤희결과
			, 입력정지_사유
			, 입력정지_시작일자
			, 입력정지_종료일자
			, 입력정지_작업자
			, 입력해지_사유
			, 입력해지_적용일자
			, 입력해지_작업자
			, 등록구분
			, a.등록사원코드
			, a.등록일자
			, a.수정사원코드
			, a.수정일자			
 from 사원_신계약입력정지 a
   inner join 사원마스터v hu on a.사원코드 = hu.사원코드 
   left outer join 사원_사용인코드 b on a.사원코드 = b.사원코드 and b.보험사코드 ='ISR112' and convert(varchar(8),getdate(),112) between b.위촉일자 and b.해촉일자 

