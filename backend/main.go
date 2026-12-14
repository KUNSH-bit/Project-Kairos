package main

import (
	"context"
	"encoding/json"
	"errors"
	"log"
	"net/http"
	"os"
	"time"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
)

type Server struct {
	db *pgxpool.Pool
}

type LoginRequest struct {
	Identifier string `json:"identifier"`
	Password   string `json:"password"`
}

type UserResponse struct {
	ID              string  `json:"id"`
	Email           string  `json:"email"`
	Role            string  `json:"role"`
	FullName        string  `json:"fullName"`
	Age             int     `json:"age"`
	RollOrFacultyID string  `json:"rollOrFacultyId"`
	Gender          string  `json:"gender"`
	Department      string  `json:"department"`
	AvatarURL       *string `json:"avatarUrl"`
}

type ImpersonateRequest struct {
	AdminID      string `json:"adminId"`
	TargetUserID string `json:"targetUserId"`
}

type RollCallRequest struct {
	SubjectID        string   `json:"subjectId"`
	SessionDate      string   `json:"sessionDate"`
	CreatedBy        string   `json:"createdBy"`
	AbsentStudentIDs []string `json:"absentStudentIds"`
}

type AssignmentCreateRequest struct {
	SubjectID   string `json:"subjectId"`
	Title       string `json:"title"`
	Description string `json:"description"`
	DueDate     string `json:"dueDate"`
	CreatedBy   string `json:"createdBy"`
}

type AnnouncementCreateRequest struct {
	SubjectID  *string `json:"subjectId"`
	Title      string  `json:"title"`
	Body       string  `json:"body"`
	AuthorName string  `json:"authorName"`
	IsUrgent   bool    `json:"isUrgent"`
}

func main() {
	ctx := context.Background()
	dbURL := os.Getenv("DATABASE_URL")
	if dbURL == "" {
		dbURL = "postgres://postgres:postgres@localhost:5432/campus_db?sslmode=disable"
	}

	poolCfg, err := pgxpool.ParseConfig(dbURL)
	if err != nil {
		log.Fatalf("invalid DATABASE_URL: %v", err)
	}
	poolCfg.MaxConns = 25
	poolCfg.MinConns = 4

	db, err := pgxpool.NewWithConfig(ctx, poolCfg)
	if err != nil {
		log.Fatalf("unable to create pgxpool: %v", err)
	}
	defer db.Close()

	if err := db.Ping(ctx); err != nil {
		log.Fatalf("database ping failed: %v", err)
	}

	srv := &Server{db: db}
	mux := http.NewServeMux()

	mux.HandleFunc("GET /health", srv.handleHealth)
	mux.HandleFunc("POST /api/auth/login", srv.handleLogin)
	mux.HandleFunc("GET /api/admin/users", srv.handleAdminUsers)
	mux.HandleFunc("POST /api/admin/impersonate", srv.handleAdminImpersonate)
	mux.HandleFunc("GET /api/timetable", srv.handleGetTimetable)
	mux.HandleFunc("GET /api/subjects/{subjectId}/roster", srv.handleGetRoster)
	mux.HandleFunc("POST /api/attendance/roll-call", srv.handleSubmitRollCall)
	mux.HandleFunc("GET /api/assignments", srv.handleGetAssignments)
	mux.HandleFunc("POST /api/assignments", srv.handleCreateAssignment)
	mux.HandleFunc("GET /api/announcements", srv.handleGetAnnouncements)
	mux.HandleFunc("POST /api/announcements", srv.handleCreateAnnouncement)

	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}

	httpServer := &http.Server{
		Addr:         ":" + port,
		Handler:      srv.corsMiddleware(mux),
		ReadTimeout:  10 * time.Second,
		WriteTimeout: 15 * time.Second,
	}

	log.Printf("Go REST API listening on :%s", port)
	if err := httpServer.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
		log.Fatalf("server error: %v", err)
	}
}

func (s *Server) corsMiddleware(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Access-Control-Allow-Origin", "*")
		w.Header().Set("Access-Control-Allow-Methods", "GET, POST, PATCH, DELETE, OPTIONS")
		w.Header().Set("Access-Control-Allow-Headers", "Content-Type, Authorization")
		if r.Method == http.MethodOptions {
			w.WriteHeader(http.StatusNoContent)
			return
		}
		next.ServeHTTP(w, r)
	})
}

func writeJSON(w http.ResponseWriter, status int, payload any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(payload)
}

func (s *Server) handleHealth(w http.ResponseWriter, r *http.Request) {
	if err := s.db.Ping(r.Context()); err != nil {
		writeJSON(w, http.StatusServiceUnavailable, map[string]string{"status": "db_unavailable"})
		return
	}
	writeJSON(w, http.StatusOK, map[string]string{"status": "ok"})
}

func (s *Server) handleLogin(w http.ResponseWriter, r *http.Request) {
	var req LoginRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil || req.Identifier == "" {
		writeJSON(w, http.StatusBadRequest, map[string]string{"error": "identifier and password required"})
		return
	}

	// Database role is authoritative: if role == 'admin', the server returns role='admin'
	// regardless of which role tab the user selected in the client.
	const q = `
		SELECT id::text, email, role, full_name, age, roll_or_faculty_id, gender, department, avatar_url
		FROM users
		WHERE (LOWER(email) = LOWER($1) OR LOWER(roll_or_faculty_id) = LOWER($1))
		  AND is_active = TRUE
		LIMIT 1
	`
	var u UserResponse
	err := s.db.QueryRow(r.Context(), q, req.Identifier).Scan(
		&u.ID, &u.Email, &u.Role, &u.FullName, &u.Age,
		&u.RollOrFacultyID, &u.Gender, &u.Department, &u.AvatarURL,
	)
	if errors.Is(err, pgx.ErrNoRows) {
		writeJSON(w, http.StatusUnauthorized, map[string]string{"error": "invalid credentials"})
		return
	}
	if err != nil {
		writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "login query failed"})
		return
	}

	writeJSON(w, http.StatusOK, map[string]any{
		"user": u,
	})
}

func (s *Server) handleAdminUsers(w http.ResponseWriter, r *http.Request) {
	const q = `
		SELECT id::text, email, role, full_name, age, roll_or_faculty_id, gender, department, avatar_url
		FROM users
		WHERE is_active = TRUE
		ORDER BY full_name ASC
		LIMIT 500
	`
	rows, err := s.db.Query(r.Context(), q)
	if err != nil {
		writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "failed to load users"})
		return
	}
	defer rows.Close()

	users := make([]UserResponse, 0)
	for rows.Next() {
		var u UserResponse
		if err := rows.Scan(
			&u.ID, &u.Email, &u.Role, &u.FullName, &u.Age,
			&u.RollOrFacultyID, &u.Gender, &u.Department, &u.AvatarURL,
		); err != nil {
			writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "row scan failed"})
			return
		}
		users = append(users, u)
	}
	writeJSON(w, http.StatusOK, users)
}

func (s *Server) handleAdminImpersonate(w http.ResponseWriter, r *http.Request) {
	var req ImpersonateRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil || req.AdminID == "" || req.TargetUserID == "" {
		writeJSON(w, http.StatusBadRequest, map[string]string{"error": "adminId and targetUserId required"})
		return
	}

	const targetQ = `
		SELECT id::text, email, role, full_name, age, roll_or_faculty_id, gender, department, avatar_url
		FROM users
		WHERE id::text = $1 AND is_active = TRUE
	`
	var target UserResponse
	err := s.db.QueryRow(r.Context(), targetQ, req.TargetUserID).Scan(
		&target.ID, &target.Email, &target.Role, &target.FullName, &target.Age,
		&target.RollOrFacultyID, &target.Gender, &target.Department, &target.AvatarURL,
	)
	if err != nil {
		writeJSON(w, http.StatusNotFound, map[string]string{"error": "target user not found"})
		return
	}

	const logQ = `
		INSERT INTO admin_impersonation_logs (admin_id, target_user_id, target_role)
		VALUES ($1::uuid, $2::uuid, $3)
	`
	_, _ = s.db.Exec(r.Context(), logQ, req.AdminID, target.ID, target.Role)

	writeJSON(w, http.StatusOK, map[string]any{
		"impersonatingUser": target,
	})
}

func (s *Server) handleGetTimetable(w http.ResponseWriter, r *http.Request) {
	dateStr := r.URL.Query().Get("date")
	if dateStr == "" {
		dateStr = time.Now().Format("2006-01-02")
	}

	const q = `
		SELECT
			ts.id::text,
			sub.id::text,
			sub.name,
			COALESCE(ov.new_room, ts.room) AS room,
			COALESCE(u.full_name, 'Faculty') AS professor_name,
			COALESCE(ov.new_start_time, ts.start_time)::text,
			COALESCE(ov.new_end_time, ts.end_time)::text,
			COALESCE(ov.status, 'scheduled') AS status,
			ov.change_note
		FROM timetable_slots ts
		JOIN subjects sub ON sub.id = ts.subject_id
		LEFT JOIN users u ON u.id = sub.professor_id
		LEFT JOIN timetable_overrides ov
			ON ov.slot_id = ts.id AND ov.override_date = $1::date
		WHERE ts.day_of_week = EXTRACT(ISODOW FROM $1::date)::int
		ORDER BY start_time ASC
	`
	rows, err := s.db.Query(r.Context(), q, dateStr)
	if err != nil {
		writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "timetable query failed"})
		return
	}
	defer rows.Close()

	type SlotDTO struct {
		ID            string  `json:"id"`
		SubjectID     string  `json:"subjectId"`
		SubjectName   string  `json:"subjectName"`
		Room          string  `json:"room"`
		ProfessorName string  `json:"professorName"`
		StartTime     string  `json:"startTime"`
		EndTime       string  `json:"endTime"`
		Status        string  `json:"status"`
		ChangeNote    *string `json:"changeNote"`
	}

	out := make([]SlotDTO, 0)
	for rows.Next() {
		var slot SlotDTO
		var startOnly, endOnly string
		if err := rows.Scan(
			&slot.ID, &slot.SubjectID, &slot.SubjectName, &slot.Room,
			&slot.ProfessorName, &startOnly, &endOnly, &slot.Status, &slot.ChangeNote,
		); err != nil {
			writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "slot scan failed"})
			return
		}
		slot.StartTime = dateStr + "T" + startOnly
		slot.EndTime = dateStr + "T" + endOnly
		out = append(out, slot)
	}
	writeJSON(w, http.StatusOK, out)
}

func (s *Server) handleGetRoster(w http.ResponseWriter, r *http.Request) {
	subjectID := r.PathValue("subjectId")
	const q = `
		SELECT u.id::text, u.full_name, u.roll_or_faculty_id
		FROM enrollments e
		JOIN users u ON u.id = e.student_id
		WHERE e.subject_id::text = $1 AND u.role = 'student'
		ORDER BY u.roll_or_faculty_id ASC
	`
	rows, err := s.db.Query(r.Context(), q, subjectID)
	if err != nil {
		writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "roster query failed"})
		return
	}
	defer rows.Close()

	type RosterDTO struct {
		StudentID  string `json:"studentId"`
		FullName   string `json:"fullName"`
		RollNumber string `json:"rollNumber"`
		IsAbsent   bool   `json:"isAbsent"`
	}

	out := make([]RosterDTO, 0)
	for rows.Next() {
		var item RosterDTO
		if err := rows.Scan(&item.StudentID, &item.FullName, &item.RollNumber); err != nil {
			writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "roster scan failed"})
			return
		}
		out = append(out, item)
	}
	writeJSON(w, http.StatusOK, out)
}

func (s *Server) handleSubmitRollCall(w http.ResponseWriter, r *http.Request) {
	var req RollCallRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil || req.SubjectID == "" {
		writeJSON(w, http.StatusBadRequest, map[string]string{"error": "subjectId required"})
		return
	}
	if req.SessionDate == "" {
		req.SessionDate = time.Now().Format("2006-01-02")
	}

	ctx := r.Context()
	tx, err := s.db.Begin(ctx)
	if err != nil {
		writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "tx begin failed"})
		return
	}
	defer tx.Rollback(ctx)

	var sessionID string
	const createSessionQ = `
		INSERT INTO attendance_sessions (subject_id, session_date, created_by)
		VALUES ($1::uuid, $2::date, NULLIF($3, '')::uuid)
		RETURNING id::text
	`
	if err := tx.QueryRow(ctx, createSessionQ, req.SubjectID, req.SessionDate, req.CreatedBy).Scan(&sessionID); err != nil {
		writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "session insert failed"})
		return
	}

	const insertRecordsQ = `
		INSERT INTO attendance_records (session_id, student_id, status)
		SELECT
			$1::uuid,
			e.student_id,
			CASE WHEN e.student_id::text = ANY($2) THEN 'absent' ELSE 'present' END
		FROM enrollments e
		WHERE e.subject_id = $3::uuid
	`
	if _, err := tx.Exec(ctx, insertRecordsQ, sessionID, req.AbsentStudentIDs, req.SubjectID); err != nil {
		writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "records insert failed"})
		return
	}

	if err := tx.Commit(ctx); err != nil {
		writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "tx commit failed"})
		return
	}

	writeJSON(w, http.StatusCreated, map[string]any{
		"sessionId":   sessionID,
		"absentCount": len(req.AbsentStudentIDs),
	})
}

func (s *Server) handleGetAssignments(w http.ResponseWriter, r *http.Request) {
	const q = `
		SELECT a.id::text, sub.id::text, sub.name, a.title, a.description, a.due_date
		FROM assignments a
		JOIN subjects sub ON sub.id = a.subject_id
		ORDER BY a.due_date ASC
	`
	rows, err := s.db.Query(r.Context(), q)
	if err != nil {
		writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "assignments query failed"})
		return
	}
	defer rows.Close()

	type AssignmentDTO struct {
		ID          string    `json:"id"`
		SubjectID   string    `json:"subjectId"`
		SubjectName string    `json:"subjectName"`
		Title       string    `json:"title"`
		Description string    `json:"description"`
		DueDate     time.Time `json:"dueDate"`
	}

	out := make([]AssignmentDTO, 0)
	for rows.Next() {
		var item AssignmentDTO
		if err := rows.Scan(&item.ID, &item.SubjectID, &item.SubjectName, &item.Title, &item.Description, &item.DueDate); err != nil {
			writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "assignment scan failed"})
			return
		}
		out = append(out, item)
	}
	writeJSON(w, http.StatusOK, out)
}

func (s *Server) handleCreateAssignment(w http.ResponseWriter, r *http.Request) {
	var req AssignmentCreateRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil || req.SubjectID == "" || req.Title == "" {
		writeJSON(w, http.StatusBadRequest, map[string]string{"error": "subjectId and title required"})
		return
	}

	const q = `
		INSERT INTO assignments (subject_id, title, description, due_date, created_by)
		VALUES ($1::uuid, $2, $3, $4::timestamptz, NULLIF($5, '')::uuid)
		RETURNING id::text
	`
	var id string
	if err := s.db.QueryRow(r.Context(), q, req.SubjectID, req.Title, req.Description, req.DueDate, req.CreatedBy).Scan(&id); err != nil {
		writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "assignment insert failed"})
		return
	}
	writeJSON(w, http.StatusCreated, map[string]string{"id": id})
}

func (s *Server) handleGetAnnouncements(w http.ResponseWriter, r *http.Request) {
	const q = `
		SELECT a.id::text, a.title, a.body, a.author_name, sub.name, a.posted_at, a.is_urgent
		FROM announcements a
		LEFT JOIN subjects sub ON sub.id = a.subject_id
		ORDER BY a.posted_at DESC
		LIMIT 100
	`
	rows, err := s.db.Query(r.Context(), q)
	if err != nil {
		writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "announcements query failed"})
		return
	}
	defer rows.Close()

	type AnnouncementDTO struct {
		ID          string    `json:"id"`
		Title       string    `json:"title"`
		Body        string    `json:"body"`
		AuthorName  string    `json:"authorName"`
		SubjectName *string   `json:"subjectName"`
		PostedAt    time.Time `json:"postedAt"`
		IsUrgent    bool      `json:"isUrgent"`
	}

	out := make([]AnnouncementDTO, 0)
	for rows.Next() {
		var item AnnouncementDTO
		if err := rows.Scan(&item.ID, &item.Title, &item.Body, &item.AuthorName, &item.SubjectName, &item.PostedAt, &item.IsUrgent); err != nil {
			writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "announcement scan failed"})
			return
		}
		out = append(out, item)
	}
	writeJSON(w, http.StatusOK, out)
}

func (s *Server) handleCreateAnnouncement(w http.ResponseWriter, r *http.Request) {
	var req AnnouncementCreateRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil || req.Title == "" || req.Body == "" {
		writeJSON(w, http.StatusBadRequest, map[string]string{"error": "title and body required"})
		return
	}

	const q = `
		INSERT INTO announcements (subject_id, title, body, author_name, is_urgent)
		VALUES ($1::uuid, $2, $3, $4, $5)
		RETURNING id::text
	`
	var id string
	if err := s.db.QueryRow(r.Context(), q, req.SubjectID, req.Title, req.Body, req.AuthorName, req.IsUrgent).Scan(&id); err != nil {
		writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "announcement insert failed"})
		return
	}
	writeJSON(w, http.StatusCreated, map[string]string{"id": id})
}