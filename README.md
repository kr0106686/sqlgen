# .pgpass 자동 생성 (비밀번호 안 물어봄)
./sqlgen.sh pass

# 테이블 생성
./sqlgen.sh create

# CRUD SQL 파일 생성
./sqlgen.sh gen

# SQL 파일 결과 확인
cat output/users.sql


| 기능      | 명령어                  | 설명                                     |
| ------- | -------------------- | -------------------------------------- |
| 테이블 생성  | `./sqlgen.sh create` | `schema.yaml` 기반으로 CREATE TABLE 실행     |
| 테이블 삭제  | `./sqlgen.sh drop`   | 스키마의 모든 테이블 DROP                       |
| CRUD 생성 | `./sqlgen.sh gen`    | 각 테이블별 CRUD SQL 생성 (`output_dir/`에 저장) |
| 비밀번호 캐싱 | `./sqlgen.sh pass`   | `~/.pgpass` 파일 자동 생성 (비밀번호 입력 안 해도 됨)  |
