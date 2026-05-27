
/*
  설명     : 도입점포조회 - combo용
  작업자   : IC,KIM
  작업일자 : 2016.04.27
*/
-- P_BranchGradeManage_도입점포조회 'AL'
CREATE proc [dbo].[P_BranchGradeManage_도입점포조회] 
 @구분  varchar(10) =''
as
  set nocount on
   
   if (@구분 = 'A') begin -- 맨앞 빈칸,회사 빼고..수수료대상인곳들만 => 점포등급관리에서 도입점포명 항목에서 사용
	   select * from ( 
		   select '' 점포코드, '' 점포명, 0 순서1
		   union all
		   select a.점포코드,a.점포명,순서1 
			 from 점포마스터v a  
			where 수수료대상유무 ='T'
			 and a.점포코드 <> '0000000001' 
			) AA
		order by 점포명  
   end
      
   else if (@구분 = 'B') begin  -- 회사 빼고..수수료대상인곳들만 => 수수료출금등록에서 사용.

           select 점포코드,점포명,순서1 
			 from 점포마스터 
			where --수수료대상유무 ='T'
			 --and 
			 점포코드 <> '0000000001' 
		   order by 점포명

   end
   
   else if (@구분 = 'C') begin -- 맨앞 회사전체, 회사 빼고..수수료대상인곳들만 => 위험충당금등록에서, 점포선택... 항목에서 사용
	
	 
	 select * from ( 
	   select '' 점포코드, '- 전체 -' 점포명, 0 순서1
		union all	
	   select 점포코드,점포명,순서1 
		 from 점포마스터 
		 where 수수료대상유무 ='T'
		  and 점포코드 <> '0000000001' 

	 	) AA
	order by 점포명  
		
   end

   else if (@구분 = 'D') begin -- 지사 전부..(현 사용 지사만 콤보에서 보이려면 콤보 클릭시 필터 적용해주기) => 마감관리에서 행추가시 지사 불러오기에 사용 , 기타공제1 기타항목에서 양식받을떄 사용..

		select	점포코드,점포명, 사용여부, 순서1
		from	점포마스터 
		where	점포코드 <> '0000000001' 
		AND		점포코드 = 지사
		order by 점포명

   end

  else if(@구분 = 'E') begin   -- 임원직, 본부레벨..

		select 점포코드, 점포명,순서1
		from 점포마스터 
		where 점포코드 not in ('0000000001','0000000010')
		and	  점포레벨 <= 2
		order by 순서1  
 
   end

  else if(@구분 = 'F') begin -- 사용여부 = T ,수수료대상인곳들만 

		select 점포코드,점포명,순서1
		from 점포마스터   
		where 사용여부 = 'T'
		and	  수수료대상유무 = 'T'
		order by 점포명
	end
	
  else if(@구분 = 'F1') begin -- 맨앞 회사전체, 사용여부 = T ,수수료대상인곳들만 
		
		select '' 점포코드, '회사전체' 점포명, 0 순서1
		union all
		select 점포코드,점포명,순서1
		from 점포마스터
		where 사용여부 = 'T'
		--and	  수수료대상유무 = 'T'
		order by 점포명
	end

  /* -- 2020.01.22 손혜진 해당 구분 사용하려면 조직 컬럼 확인후 사용할것
   else if (@구분 = 'G') begin -- 지점 전부..(현 사용 지점만 콤보에서 보이려면 콤보 클릭시 필터 적용해주기) => 마감관리에서 행추가시 지점 불러오기에 사용 

		select	점포코드,점포명, 사용여부, 순서1,지사,지사명
		from	점포마스터V
		where	점포코드 <> '0000000001' 
		AND		점포코드 = 지점
		order by 점포명

   end
   
	else if (@구분 = 'G1') begin -- 지사, 지점 전부..(현 사용 점포만 콤보에서 보이려면 콤보 클릭시 필터 적용해주기) 

		select  점포코드, 점포명, 사용여부, 점포분류, 순서1, 지사, 지사명, 지점, 지점명
		from	점포마스터V
		where	점포코드 <> '0000000001' 
		AND		점포분류 BETWEEN '04' AND '05'
		order by 점포명

   end
	*/
  else if(@구분 = 'H') begin -- 현 사용하는 조직 전부..지점레벨까지 => 
		
		select  점포코드,점포명,0 순서 from 점포마스터  where 점포코드 = '0000000001' 
		UNION ALL
		select * from ( 
			SELECT 점포코드,점포명,1 순서 
			FROM 점포마스터 
			where 점포코드 > '0000000009'
			AND 점포분류 < '06'
			AND 사용여부 = 'T' 
			) AA
		 ORDER BY 순서, 점포명

  end

  	else if (@구분 = 'XX') begin -- 임시 과거 지사, 지점 전부..(현 사용 점포만 콤보에서 보이려면 콤보 클릭시 필터 적용해주기) 기타공제2 엑셀업로드시 임시 사용중.. 나중에 현코드로 가져올것 G1

		select  과거조직코드, 점포코드, 점포명, 사용여부, 점포분류, 순서1
		from	점포마스터 
		where	점포코드 <> '0000000001' 
		AND		점포분류 BETWEEN '04' AND '05'
		order by 점포명
 
   end


   else if (@구분 = 'BL') begin -- 지사전용 게시판에서 조직읽기권한에서 사용

		select  점포코드, 점포명
		from	점포마스터 
		where	점포코드 <> '0000000001' 
		and		점포분류 not in ('00','01','02','03')
		order by 점포명
 
   end

   else if (@구분 = 'AL') begin -- 팀레벨까지 전부 (조직 컴포넌트 따로 쓰일때 사용)
	
		select	'' as 점포코드, '- 전체 -' as 점포명, '' as 점포분류,'' as 직상점포코드, 0 as 순서

		union all

		select	점포코드 ,점포명, 점포분류, 직상점포코드 , case when 점포코드 = '0000000010' then 999999999000000000 else 순서3 end 순서 
		from		점포변경이력V
		where	점포코드 <> '0000000000'
		and		사용여부 = 'T'
		and		convert(varchar(6),getdate(),112) between 시작년월 and 종료년월
			  
		order by  순서,점포분류,점포코드
 
   end

  --MFS GA : 수수료회차별지급율 화면에서 사용
  ELSE IF(@구분 = 'BONBU') BEGIN --본부단위 레벨만 조회
	   SELECT  점포코드,점포명,0 AS 순서 from 점포마스터 (NOLOCK)  where 점포코드 = '0000000001' 
	   UNION ALL
       SELECT 점포코드,점포명,1 AS 순서 
	     FROM  점포변경이력V (NOLOCK)
		WHERE 직상점포코드 = '0000000001' 
		  AND 사용여부 = 'T'
		  AND CONVERT(VARCHAR(6),GETDATE(),112) BETWEEN 시작년월 AND 종료년월
		ORDER BY 순서
  END

