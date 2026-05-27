
/*
  - 일정관리
  - 2016.10.08
  - JY,Choi
  P_SY_일정관리_메인페이지 'h','admin'
*/
CREATE proc [dbo].[P_SY_일정관리_메인페이지] 
@GBN      varchar(1) ='h',
@사원번호 varchar(10)=''
  
AS 
 IF @GBN = 'h' BEGIN  -- 메인페이지에서 조회시 

	select top 6  
            사원번호,
			시작일자,
			시작시간,
			종료일자,
			종료시간,
			일정제목,
			일정내용,
			종일여부,
			일정순서,
			순서여부,
			/*
			CASE WHEN 종일여부 >0 then concat('[종일] ',(case when len(일정제목) > 14 then left(일정제목,14) +'..' else 일정제목 end)) 
			     ELSE concat('[',SUBSTRING(시작시간,1,2),':',SUBSTRING(시작시간,3,2),'] ',(case when len(일정제목) > 14 then left(일정제목,14) +'..' else 일정제목 end)) end as 간소일정,
            */
			CASE WHEN 종일여부 > 0 then '[종일] '+(case when len(일정제목) > 20 then left(일정제목,20) +'..' else 일정제목 end)
			     ELSE '['+SUBSTRING(시작시간,1,2)+':'+SUBSTRING(시작시간,3,2)+'] '+(case when len(일정제목) > 20 then left(일정제목,20) +'..' else 일정제목 end)
				 END  AS 간소일정,

				 'URL(theme://images/ico_MAIN_Bullet.png)' as 이미지경로,	
			'' as 조회날짜,
			일련번호,
			datediff(d,시작일자,종료일자) as 일정기간,
			'' 위치순서,
			'' GBN
 	from SY_일정관리(nolock)
	 where 사원번호 =   @사원번호 
	  -- and (시작일자 = convert(varchar(8),getdate(),112) )--
	  AND  종료일자 >= convert(varchar(8),getdate(),112) 
     order by 종료일자 DESC, 시작시간 

 END 
  
