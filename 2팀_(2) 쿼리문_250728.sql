--■■■ 관리자 ■■■--
-- ○ 로그인
-- 아이디를 조회, 비밀번호 조회, 로그인을 성공하면 1, 실패하면 0 반환
-- 이름 앞에 (퇴사)가 있으면 로그인 할 수 없음
SELECT COUNT(DECODE(SUBSTR(NAME, 1, 4), '(퇴사)', NULL, 1))"로그인결과"
FROM ADMIN
WHERE AID = 'A250723002' 	-- 로그인 아이디
  AND PW = '777777-333333'; -- 비밀번호
  
  
  
-- ○ 계정 관리  
-- 자기 정보 수정 - TEL
UPDATE ADMIN
SET TEL = ''  	-- 변경되는 전화번호
WHERE AID = '';	-- 로그인된 관리자 계정

-- 자기 정보 수정 - PW  
UPDATE ADMIN
SET PW  = ''  	-- 변경되는 비밀번호
WHERE AID = '';	-- 로그인된 관리자 계정  



-- ○관리자 관리
-- 관리자 등록
INSERT INTO ADMIN(AID, NAME, PW)
VALUES('A250724003', '유진수','sist05');
-- AID가 자동생성 되야 하므로 프로시저가 필요함
-- 이때, 프로시저 내에서 이름 앞에 (퇴사)가 붙은 채로
-- 작성하려고 하면 예외처리로 날려버려야 함


-- 관리자 삭제
UPDATE ADMIN
SET NAME = '(퇴사)'|| NAME
WHERE AID = 'A250723002';



-- ○ 교수자 관리
-- 교수 등록
-- 이름, 주민등록번호를 입력
INSERT INTO PROFESSOR(PID , NAME, SSN)
VALUES('P250723003', '교수님','777777-4444444');
-- PID가 자동생성 되야 하므로 프로시저가 필요함
-- 이때, 프로시저 내에서 이름 앞에 (퇴사)가 붙은 채로
-- 작성하려고 하면 예외처리로 날려버려야 함
-- 주민등록번호 유효성 검사도 진행해야 함.

-- 교수 출력
-- 교수자명, 배정된 과목, 과목기간, 교재명, 강의실, 강의진행여부
-- ORDER BY 는 과목기간(STARTDATE)를 기준
SELECT
    P.NAME "교수자명",
    ST.TITLE "배정과목명",
    TO_CHAR(S.STARTDATE, 'YYYY-MM-DD') || ' ~ ' || TO_CHAR(S.ENDDATE, 'YYYY-MM-DD') "과목기간",
    T.TEXTBOOK "교재명",
    R.CLASSROOM "강의실",
    CASE 
        WHEN SYSDATE BETWEEN S.STARTDATE AND S.ENDDATE THEN '진행중'
        WHEN SYSDATE < S.STARTDATE THEN '진행예정'
		WHEN S.PID IS NULL THEN '배정없음'
        ELSE '종료'
    END "강의진행여부"
FROM 
    SUBJECT S
RIGHT JOIN PROFESSOR P ON S.PID = P.PID
LEFT JOIN SUBJECT_TYPE ST ON S.S_CODE = ST.S_CODE
LEFT JOIN TEXTBOOK T ON S.BOOK_ID = T.BOOK_ID
LEFT JOIN COURSE C ON S.COURSE_ID = C.COURSE_ID
LEFT JOIN CLASSROOM R ON C.ROOM_ID = R.ROOM_ID
ORDER BY S.STARTDATE;


-- 과목을 배정받지 못한 교수를 조회할 수 있는 기능
SELECT T.교수명, T.교수ID, T.전화번호, T.강의진행여부
FROM 
(
	SELECT P.NAME"교수명", P.PID"교수ID", P.TEL"전화번호"
		 ,  CASE 
				WHEN SYSDATE BETWEEN S.STARTDATE AND S.ENDDATE THEN '진행중'
				WHEN SYSDATE < S.STARTDATE THEN '진행예정'
				WHEN S.PID IS NULL THEN '배정없음'
			ELSE '종료'
			END "강의진행여부"
	FROM PROFESSOR P 
	LEFT JOIN SUBJECT S 
		ON P.PID = S.PID
)T
WHERE T.강의진행여부 = '배정없음';


-- 가르치는 과목 기준으로 교수를 조회하는 기능
SELECT 
    P.NAME "교수이름",
        P.PID "교수ID",
    P.TEL "전화번호",
    ST.TITLE "과목명",
        S.STARTDATE || '~' || S.ENDDATE "과목기간",
        CASE 
        WHEN SYSDATE BETWEEN S.STARTDATE AND S.ENDDATE THEN '진행중'
        WHEN SYSDATE < S.STARTDATE THEN '진행예정'
		WHEN S.PID IS NULL THEN '배정없음'
        ELSE '종료'
    END "강의진행여부"
FROM 
    SUBJECT S
RIGHT JOIN 
    PROFESSOR P ON S.PID = P.PID
LEFT JOIN 
    SUBJECT_TYPE ST ON S.S_CODE = ST.S_CODE;


-- 교수자 정보 수정 - 이름, SSN, PW, TEL
-- (DATE 관련은 수정 불가)
UPDATE PROFESSOR
SET NAME ='', SSN='', PW='', TEL='' 
WHERE PID = '';
-- 교수자가 자신의 정보를 수정하는 UPDATE와
-- 관리자가 교수의 정보를 수정하는 UPDATE를 합치기 위해
-- 프로시저로 관리하기로 함


-- 교수자 삭제
-- 교수자 퇴사시 이름 앞에 (퇴사)를 붙임
UPDATE PROFESSOR
SET NAME = '(퇴사)' || NAME 
WHERE PID = 'P250724004' ;
-- 강의중인 교수는 (퇴사)처리할 수 없도록 해야함



-- ○ 과정 관리
-- 과정 등록
-- 과정명, 과정기간(시작 연월일, 끝 연월일), 강의실 정보
INSERT INTO COURSE(COURSE_ID, C_CODE, STARTDATE, ENDDATE, ROOM_ID)
VALUES('OC_FS002_250801', 'C_FS002',TO_DATE('2025-08-01', 'YYYY-MM-DD'), TO_DATE('2026-02-10', 'YYYY-MM-DD'), 'R_A102');
-- 강의실정보를 입력할 때 그 기간동안 이미 사용중인 강의실이면 사용 못하도록,
-- COURSE_ID는 자동 부여되도록 해야하기 때문에 프로시저 처리


-- 과정 출력
-- 과정명, 강의실, 과목명, 과목 기간(시작 연월일, 끝 연월일), 교재 명, 교수자 명
-- 과목이 배정되지 않은 과정이 있을 수 있음
-- 폐강된 과정(COURSE_ID앞에 (!)가 붙어있는애)은 과정명 앞에 (폐강)이 붙도록
-- SUBJECT_ID 앞에 (!) 가 붙어있으면 과목명 앞에 (!) 가 표시되어 있어야 함
SELECT DECODE(SUBSTR(C.COURSE_ID, 1, 3), '(!)', '(폐강)'||CT.TITLE, CT.TITLE) "과정명"
	 , CR.CLASSROOM "강의실", DECODE(SUBSTR(C.COURSE_ID, 1, 3), '(!)', '(폐강)'||ST.TITLE, ST.TITLE) "과목명"
     , TO_CHAR(S.STARTDATE, 'YYYY-MM-DD') || ' ~ ' ||  TO_CHAR(S.ENDDATE, 'YYYY-MM-DD') "과목 기간"
     , T.TEXTBOOK "교재 명", P.NAME "교수자 명"
FROM COURSE_TYPE CT 
JOIN COURSE C ON CT.C_CODE = C.C_CODE
JOIN CLASSROOM CR ON C.ROOM_ID = CR.ROOM_ID
LEFT JOIN SUBJECT S ON REPLACE(C.COURSE_ID, '(!)', '') = REPLACE(S.COURSE_ID, '(!)', '')
LEFT JOIN SUBJECT_TYPE ST ON S.S_CODE = ST.S_CODE
LEFT JOIN TEXTBOOK T ON S.BOOK_ID = T.BOOK_ID
LEFT JOIN PROFESSOR P ON S.PID = P.PID
ORDER BY S.STARTDATE;


-- 과정 수정
-- 과정기간, 강의실 ID
UPDATE COURSE
SET STARTDATE = TO_DATE('', 'YYYY-MM-DD')	-- 
  , ENDDATE = TO_DATE('', 'YYYY-MM-DD')
  , ROOM_ID = ''
WHERE COURSE_ID = '';
-- 과정기간 수정할 때 이미 등록된 과정중에 강의실 사용이 겹치게 되면 안되도록
-- 해야 하기 때문에 프로시저로 처리


-- 과정 삭제 
-- 5명 미만이 신청하여 폐강되는 경우 COURSE_ID 앞에 (!)를 붙임
UPDATE COURSE
SET COURSE_ID = '(!)' || COURSE_ID
WHERE 5 > (SELECT COUNT(*)
           FROM COURSE
           WHERE COURSE_ID = 'OC_FS001_250823');
UPDATE COURSE
-- 데이터 무결성 문제로 인해 프로시저를 사용해서 업데이트를 할 필요가 있음
-- SUBJECT안에 있는 COURSE_ID도 한꺼번에 수정하는 식으로 진행해야 함




-- ○ 과목 관리
-- 과목 등록
-- 과정명, 과목명, 과목 기간(시작 연월일, 끝 연월일), 교재 명, 교수자 명
-- 과정등록이 선행되어야 함
-- 담당 교수자가 그 기간에 다른 강의를 가르치고 있는 상황이면 배정 불가
INSERT INTO COURSE(COURSE_ID, C_CODE, STARTDATE, ENDDATE, ROOM_ID)
VALUES('OC_FS002_250801', 'C_FS002',TO_DATE('2025-08-01', 'YYYY-MM-DD'), TO_DATE('2026-02-10', 'YYYY-MM-DD'), 'R_A102');
-- 폐강된 과정에는(COURSE_ID 앞에 (!)가 붙어있음) INSERT가 불가능하도록 하는 트리거
-- 담당 교수자가 기간에 강의를 진행중이면 INSERT가 불가능하도록 하는 트리거
-- 교재가 과목이랑 연결되어 있는데 안맞으면 안됨(21번의 쿼리문 참조)


-- 과목 출력
-- 과정명, 강의실, 과목명, 과목 기간(시작 연월일, 끝 연월일), 교재 명, 교수자 명
-- 폐강된 과정(COURSE_ID앞에 (!)가 붙어있는애)은 과정명 앞에 (폐강)이 붙도록
-- SUBJECT_ID 앞에 (!) 가 붙어있으면 과목명 앞에 (!) 가 표시되어 있어야 함
SELECT DECODE(SUBSTR(C.COURSE_ID, 1, 3), '(!)', '(폐강)'||CT.TITLE, CT.TITLE) "과정명"
     , CR.CLASSROOM "강의실", DECODE(SUBSTR(C.COURSE_ID, 1, 3), '(!)', '(폐강)'||ST.TITLE, ST.TITLE) "과목명"
     , TO_CHAR(S.STARTDATE, 'YYYY-MM-DD') || ' ~ ' || TO_CHAR(S.ENDDATE, 'YYYY-MM-DD') "과목 기간"
     , T.TEXTBOOK "교재 명", P.NAME "교수자 명"
	 , C.COURSE_ID
FROM COURSE_TYPE CT 
JOIN COURSE C ON CT.C_CODE = C.C_CODE
JOIN CLASSROOM CR ON C.ROOM_ID = CR.ROOM_ID
JOIN SUBJECT S ON REPLACE(C.COURSE_ID, '(!)', '') = REPLACE(S.COURSE_ID, '(!)', '')
JOIN SUBJECT_TYPE ST ON S.S_CODE = ST.S_CODE
JOIN TEXTBOOK T ON S.BOOK_ID = T.BOOK_ID
JOIN PROFESSOR P ON S.PID = P.PID
ORDER BY S.STARTDATE;


-- 과목 수정
-- 교수자ID, 과목기간, 교재코드
UPDATE SUBJECT
SET PID = 'P250723001'
WHERE SUBJECT_ID = 'OS_OCFS001250823_004';

UPDATE SUBJECT
SET STARTDATE = TO_DATE('2025-12-28', 'YYYY-MM-DD')
WHERE SUBJECT_ID = 'OS_OCFS001250823_004';

UPDATE SUBJECT
SET BOOK_ID = 'T_JA001'
WHERE SUBJECT_ID = 'OS_OCFS001250823_004' AND S_CODE = (SELECT S_CODE
                                                       FROM TEXTBOOK
                                                       WHERE BOOK_ID = T_HT001);
-- 과목 기간이 과정 기간 안에 포함되어 있어야 하고, 
-- 과정 안에 포함되어 있는 다른 과목의 과목기간과 겹치면 안되기 때문에 프로시저 처리


-- 과목 삭제
-- 과정이 폐강되어 과목도 삭제가 필요한 경우에는
-- SUBJECT_ID 앞에 (!) 가 붙음
UPDATE SUBJECT
SET SUBJECT_ID = '(!)' || SUBJECT_ID
WHERE SUBJECT_ID = (SELECT SUBJECT_ID
                    FROM SUBJECT
                    WHERE SUBSTR(COURSE_ID, 1, 4) = '(폐강)');
-- 과정 폐강 처리가 이루어진다는 가정 하에 실행 가능한 코드
-- 프로시저 처리를 해야함



-- ○ 학생 관리
-- 학생 등록
-- 학생 이름, 주민등록번호
INSERT INTO STUDENT(SID, NAME, SSN)
VALUES('S250723007', '김문정', '011023-4231245');
-- SID가 자동으로 생성되어야 하고 주민등록번호 유효성 검사도 해야하기 때문에
-- 프로시저 처리로 진행하게 됨


-- 과정에 학생 등록
INSERT INTO COURSE_STUDENT(C_SID, SID, COURSE_ID)
VALUES(REPLACE(REPLACE((SUBSTR('S250722004', 2) || SUBSTR('OC_FS001_250823', 4)), '0', ''), '_', ''), 'S250722004', 'OC_FS001_250823');
-- C_SID가 자동생성되어야 하기 때문에 프로시저로 처리해야 함

-- 과정에 학생 삭제
DELETE 
FROM COURSE_STUDENT
WHERE C_SID = '';


-- 학생 출력 
-- 학생 이름, 과정명, 수강과목, 수강과목 총점
SELECT ST.NAME "학생 이름", CT.TITLE "과정명", SJT.TITLE "수강과목"
     , SR.CHULSUK "출석", SR.PILGI "필기", SR.SILGI "실기"
	 , (SR.CHULSUK+SR.PILGI+SR.SILGI) "총점"
FROM STUDENT ST
LEFT JOIN COURSE_STUDENT CS ON ST.SID = CS.SID
JOIN COURSE C ON CS.COURSE_ID = C.COURSE_ID
JOIN COURSE_TYPE CT ON C.C_CODE = CT.C_CODE
JOIN SUBJECT SJ ON CS.COURSE_ID = SJ.COURSE_ID
JOIN SUBJECT_TYPE SJT ON SJ.S_CODE = SJT.S_CODE
JOIN SCORE SR ON SJ.SUBJECT_ID = SR.SUBJECT_ID AND CS.C_SID = SR.C_SID
ORDER BY SJ.STARTDATE DESC, 7 DESC, 1 DESC;


-- 학생 수정
-- 이름, SSN, PW, TEL
UPDATE STUDENT
SET NAME = '이동건'
WHERE SID = 'S250723007';

UPDATE STUDENT
SET SSN = '010123-3333444'
WHERE SID = 'S250723007';

UPDATE STUDENT
SET PW = '1234567'
WHERE SID = 'S250723007';

UPDATE STUDENT
SET TEL = '010-1212-3434'
WHERE SID = 'S250723007';


-- 학생 삭제
-- 탈퇴 요청 시 이름 앞에 (탈퇴)를 붙임
UPDATE STUDENT
SET NAME = '(탈퇴)' || NAME
WHERE SID = 'S250723007';


-- 학생 중도탈락 처리
-- 중도탈락 처리할 수 있도록
-- 0번 기타사유일 시에는 메모도 입력해야 함
INSERT INTO FAILED_STUDENT(NUM, C_SID, TYPE, MEMO, DATE_CREATED)
VALUES(5,'257224FS125823', 1, '어쩌고저쩌고', SYSDATE);
-- 동일 C_SID는 입력할 수 없도록 해야함
-- TYPE이 0일 경우 MEMO가 NULL일 수 없도록 해야 함


-- 중도탈락 삭제 처리
DELETE
FROM FAILED_STUDENT
WHERE NUM = 1;





--■■■ 교수자 ■■■--
-- ○ 로그인
-- 아이디를 조회, 비밀번호 조회, 로그인을 성공하면 1, 실패하면 0
-- 이름 앞에 (퇴사)가 있으면 로그인 할 수 없음
SELECT COUNT(DECODE(SUBSTR(NAME, 1, 4), '(퇴사)', 0, 1))"로그인결과"
FROM PROFESSOR
WHERE PID = '123456' 
  AND NVL(PW, SUBSTR(SSN, 8)) = '123456';  
  
  
-- ○ 계정 관리
-- 자기 정보 수정
UPDATE PROFESSOR
SET TEL='010-1234-1234', PW ='저쩌구'
WHERE PID='P250723002';
-- TEL, PW 를 제외한 컬럼은 수정하지 못 하도록
-- TEL은 형식에 맞는지 확인 해야함
-- 관리자의 UPDATE와 합치기 위해 트리거 처리


-- ○ 로그인 후 표시 화면
-- 자신이 강의중인, 또는 강의 예정인 과목의 과목명과 과목의 시작일, 끝일, 교재명
SELECT P.NAME, ST.TITLE"과목명" , S.STARTDATE || '~' || S.ENDDATE"과목기간", T.TEXTBOOK"교재명"
	 , CASE
			WHEN SYSDATE BETWEEN S.STARTDATE AND S.ENDDATE THEN '진행중'
			WHEN SYSDATE < S.STARTDATE THEN '진행예정'
		ELSE '종료'
	   END "강의진행여부"
FROM SUBJECT S
LEFT JOIN SUBJECT_TYPE ST ON S.S_CODE=ST.S_CODE
LEFT JOIN TEXTBOOK T ON T.BOOK_ID=S.BOOK_ID
JOIN PROFESSOR P ON S.PID = P.PID
WHERE ((SYSDATE>S.STARTDATE AND SYSDATE<S.ENDDATE)
   OR SYSDATE<S.STARTDATE)
  AND S.PID = 'P250724002'
ORDER BY S.STARTDATE;


-- 배점 입력
UPDATE SUBJECT
SET CHULSUK = 
  , SILIGI = 
  , PILGI = 
WHERE SUBJECT_ID = '';
-- 3개 합쳐서 100점이 나오도록 하는 트리거가 필요함
-- 관리자의 SUBJECT_UPDATE와 함께 사용하도록 하기


-- ○ 성적입력
-- 자신이 강의한 과목에 대해서 ENDDATE가 지난 과목을 조회할 수 있음
-- 총 몇 명인지 조회할 수 있음
SELECT ST.TITLE"과목명", COUNT(*)"성적 미입력 인원"
FROM SUBJECT S
LEFT JOIN SUBJECT_TYPE ST ON S.S_CODE = ST.S_CODE
RIGHT JOIN COURSE_STUDENT CS ON CS.COURSE_ID = S.COURSE_ID
WHERE S.ENDDATE < SYSDATE
  AND (SELECT COUNT(*)
       FROM SCORE
	   WHERE C_SID = CS.C_SID) = 0
  AND (SELECT COUNT(*)
       FROM FAILED_STUDENT
	   WHERE C_SID = CS.C_SID) = 0
  AND SUBSTR(CS.COURSE_ID, 1, 3) != '(!)'
  AND S.PID = 'P250724002'
GROUP BY ST.TITLE;


-- 성적입력 화면에 보일 교수의 ENDDATE가 지난 과목을 조회하고
-- 그 과목에 속한 학생들의 리스트를 보여줌
SELECT ST.TITLE"과목명", SD.NAME"이름"
FROM SUBJECT S
LEFT JOIN SUBJECT_TYPE ST ON S.S_CODE = ST.S_CODE
RIGHT JOIN COURSE_STUDENT CS ON CS.COURSE_ID = S.COURSE_ID
JOIN STUDENT SD ON SD.SID = CS.SID
WHERE S.ENDDATE < SYSDATE
  AND (SELECT COUNT(*)
       FROM SCORE
	   WHERE C_SID = CS.C_SID) = 0
  AND (SELECT COUNT(*)
       FROM FAILED_STUDENT
	   WHERE C_SID = CS.C_SID) = 0
  AND SUBSTR(CS.COURSE_ID, 1, 3) != '(!)'
  AND S.PID = 'P250724002';


-- 성적 입력
-- 자신이 강의한 과목에 대해서 ENDDATE가 지난 과목을 입력할 수 있음
-- 수강학생들의 이름은 자동으로 입력되어 있고, 중도탈락 학생은 제외됨
-- 출결, 실기, 필기를 개개인마다 입력해줘야 함
INSERT INTO SCORE(C_SID,SUBJECT_ID, CHULSUK, SILGI, PILGI) VALUES(V_C_SID, V_SUBJECT_ID, '10','10','10');
-- ENDDATE가 지난 과목만 할 수 있도록 처리해야 함
-- 배점과 점수가 조건이 맞지 않을 경우 예외처리
-- 무조건 양수의 값으로...아닐 경우 예외처리


-- 성적 수정
-- 입력된 성적 정보는 수정할 수 있음
UPDATE SCORE
SET PILGI = 
WHERE SCORE_ID = 'Q1234';
-- 배점과 점수가 조건이 맞지 않을 경우예외처리
-- 무조건 양수의 값으로...아닐 경우 예외처리


-- 성적 삭제
-- 입력된 성적 정보는 삭제할 수 있음
DELETE
FROM SCORE
WHERE SCORE_ID='Q1234';


-- ○ 성적 출력
-- 자신이 강의한 과목 중 ENDDATE가 지난 과목에 대해서
-- 과목명, 과목 기간(시작 연월일, 끝 연월일), 교재 명, 학생 명, 출결, 실기, 필기, 총점, 등수
-- 수강한 모든 학생 출력, 중도탈락하여 성적이 입력되지 않은 학생은 출력되지 않음
-- 과목은 수강하였고 성적도 입력 했는데 이후에 과정에서 중도탈락한 학생이면 이름 앞에 (중도탈락)이라고 표시되어야 함
SELECT CASE WHEN (SELECT COUNT(*)
                                  FROM FAILED_STUDENT
                                  WHERE C_SID = CS.C_SID) = 1 THEN '(중도탈락)'||SD.NAME
                                  ELSE SD.NAME
           END "학생이름"
         , CT.TITLE "과정명", ST.TITLE "과목명", SJ.STARTDATE ||'~'|| SJ.ENDDATE "과목기간", T.TEXTBOOK "교재명"
     , S.CHULSUK "출석", S.SILGI "실기", S.PILGI "필기",(S.CHULSUK+ S.SILGI + S.PILGI) "총점"
	 , RANK() OVER(PARTITION BY SJ.SUBJECT_ID ORDER BY S.CHULSUK+ S.SILGI + S.PILGI DESC) "등수"
FROM SUBJECT SJ JOIN SUBJECT_TYPE 	ST ON SJ.S_CODE = ST.S_CODE            --과목기간, 과목명
                JOIN COURSE       	C  ON SJ.COURSE_ID = C.COURSE_ID       --교재명
                JOIN COURSE_TYPE  	CT ON CT.C_CODE = C.C_CODE
                JOIN TEXTBOOK     	T  ON T.BOOK_ID = SJ.BOOK_ID           --교재명
                JOIN COURSE_STUDENT CS ON CS.COURSE_ID = C.COURSE_ID
                JOIN STUDENT      	SD ON SD.SID = CS.SID                  --학생명
				JOIN SCORE 			S  ON S.C_SID = CS.C_SID AND S.SUBJECT_ID = SJ.SUBJECT_ID
WHERE SJ.PID = 'P250724005'
ORDER BY SJ.STARTDATE DESC, 10;





--■■■  학생  ■■■--
-- ○ 과정 조회
-- 강의 예정인 과정이 뜸. 단, 20명 정원이 다 찼어도 떠야 함.
-- 과정명과 수강신청 인원, 과목명을 확인할 수 있음
SELECT
    CT.TITLE "과정명",
    TO_CHAR(COUNT(CS.C_SID)) || '/20' "수강신청인원",
    ( SELECT LISTAGG(ST2.TITLE, ' | ') WITHIN GROUP (ORDER BY ST2.TITLE)
	  FROM SUBJECT SJ2
	  JOIN SUBJECT_TYPE ST2 ON SJ2.S_CODE = ST2.S_CODE
	  WHERE SJ2.COURSE_ID = C.COURSE_ID
    ) "과목명"
FROM COURSE C
JOIN COURSE_TYPE 	CT ON C.C_CODE = CT.C_CODE
JOIN COURSE_STUDENT CS ON C.COURSE_ID = CS.COURSE_ID
WHERE C.STARTDATE > SYSDATE
GROUP BY CT.TITLE, C.COURSE_ID;


-- ○ 로그인 
-- 아이디를 조회, 비밀번호 조회, 로그인을 성공하면 1, 실패하면 0
-- 이름 앞에 (탈퇴)가 있으면 로그인 할 수 없음
-- 중도탈락 학생도 로그인 할 수 있음
SELECT COUNT(DECODE(SUBSTR(NAME, 1, 4), '(탈퇴)', NULL, 1))"로그인결과"
FROM STUDENT
WHERE SID = 'S250722004' 
  AND NVL(PW, SUBSTR(SSN, 8)) = '4055027';  
  

-- ○ 정보 수정
UPDATE STUDENT
SET TEL='010-1111-2222', PW='1234' 
WHERE SID='S250722001';
-- 관리자의 학생 수정이랑 같이 엮기


-- ○ 표시화면
-- 자신이 듣고 있는 과정명, 시작 끝 기간이 표시됨
SELECT CT.TITLE"과정명"
         , C.STARTDATE|| '~' || C.ENDDATE "과정기간"
FROM COURSE C 
JOIN COURSE_STUDENT CS ON C.COURSE_ID=CS.COURSE_ID
JOIN STUDENT S ON S.SID=CS.SID
JOIN COURSE_TYPE CT ON C.C_CODE = CT.C_CODE
WHERE S.SID='S250724043';


-- 과목 조회를 누르면 과목의 시작 끝 기간, 교사명, 교재명이 표시됨
SELECT SJT.TITLE"과목명"
         , P.NAME "교사명"
         , T.TEXTBOOK "교재명"
		 , S.STARTDATE|| '~' || S.ENDDATE "과목기간"
		 , CASE 
				WHEN SYSDATE BETWEEN S.STARTDATE AND S.ENDDATE THEN '진행중'
				WHEN SYSDATE < S.STARTDATE THEN '진행예정'
		   ELSE '종료'
		   END "강의진행여부"
FROM SUBJECT 		S 
JOIN SUBJECT_TYPE 	SJT ON S.S_CODE = SJT.S_CODE
JOIN PROFESSOR 		P 	ON S.PID=P.PID
JOIN TEXTBOOK 		T 	ON S.BOOK_ID=T.BOOK_ID
JOIN COURSE 		C 		ON S.COURSE_ID = C.COURSE_ID
JOIN COURSE_STUDENT CS 	ON C.COURSE_ID = CS.COURSE_ID
JOIN STUDENT 		ST 	ON ST.SID = CS.SID
WHERE ST.SID = 'S250724043';


-- ○ 성적 출력
-- 자신이 수강한 ENDDATE가 끝난 과목만 출력되어야 함.
-- 학생 이름, 과정명, 과목명, 교육 기간(시작 연월일, 끝 연월일)
-- , 교재 명, 출결, 실기, 필기, 총점, 등수
SELECT T.학생이름, T.과정명, T.과목명, T.교육기간, T.교재명, T.출석"출결", T.실기, T.필기, T.총점, T.등수
FROM 
(
	SELECT SD.NAME "학생이름", CT.TITLE "과정명", ST.TITLE "과목명", SJ.STARTDATE||'~'||SJ.ENDDATE "교육기간", T.TEXTBOOK "교재명"
			 , S.CHULSUK "출석", S.SILGI "실기", S.PILGI "필기"
			 ,(S.CHULSUK+ S.SILGI + S.PILGI) "총점"
			 , RANK() OVER(PARTITION BY S.SUBJECT_ID ORDER BY S.CHULSUK+ S.SILGI + S.PILGI DESC) "등수", SD.SID"SID"
	FROM SUBJECT SJ LEFT JOIN SUBJECT_TYPE ST 	ON SJ.S_CODE = ST.S_CODE
					JOIN COURSE         C   	ON SJ.COURSE_ID = C.COURSE_ID
					JOIN COURSE_TYPE    CT  	ON CT.C_CODE = C.C_CODE
					JOIN TEXTBOOK       T  		ON T.BOOK_ID = SJ.BOOK_ID
					JOIN COURSE_STUDENT CS 		ON CS.COURSE_ID = C.COURSE_ID
					JOIN SCORE          S    	ON SJ.SUBJECT_ID = S.SUBJECT_ID AND CS.C_SID= S.C_SID
					JOIN STUDENT        SD  	ON SD.SID = CS.SID
	WHERE SJ.ENDDATE < SYSDATE
)T
WHERE T.SID = 'S250724023';



SELECT *
FROM TEXTBOOK;

SELECT *
FROM COURSE;

EXEC PRC_COURSE_INSERT('C_FS001', '2028-01-01', '2029-01-01', 'R_A101');
--OC_FS001_280101

EXEC PRC_SUBJECT_INSERT('OC_FS001_280101', 'S_FT001', 'P250724006', '2028-01-01', '2028-02-01', 'T_HT002');
EXEC PRC_SUBJECT_INSERT('OC_FS001_280101', 'S_FT001', 'P250724006', '2028-02-02', '2028-03-01', 'T_FT001');