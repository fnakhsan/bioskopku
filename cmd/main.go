package main

import (
	"context"
	"fmt"
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"bioskopku/internal/app/auth"
	"bioskopku/internal/config"
	"bioskopku/internal/infrastructure/cache"
	"bioskopku/internal/infrastructure/database"
	"bioskopku/internal/pkg/jwt"
	logger "bioskopku/internal/pkg/logging"
	"bioskopku/internal/pkg/utils"

	"github.com/gin-gonic/gin"
	"github.com/go-playground/validator/v10"
)

func main() {
	ctx := context.Background()

	// Load configuration
	cfg, err := config.LoadConfig(".env")
	if err != nil {
		log.Fatalf("Failed to load config: %v", err)
	}

	// Initialize logger
	logger.Init()
	logger.Info("Starting Server")

	// Initialize database
	db, err := database.NewDatabase(ctx, &cfg.Database)
	if err != nil {
		log.Fatalf("Failed to connect to database: %v", err)
	}
	defer db.Close()

	// Initialize Redis cache
	redisCache := cache.NewRedisCache(cfg.Cache)
	defer redisCache.Close()

	// Initialize shared services using configuration
	jwtService := jwt.NewJWTService(cfg.JWT.SecretKey, cfg.JWT.Issuer)
	passwordService := utils.NewPasswordService()
	validator := validator.New()

	// Initialize Gin router
	router := gin.Default()

	// Setup routes with shared dependencies
	router.GET("/healthz", func(c *gin.Context) {
		c.JSON(http.StatusOK, gin.H{"status": "ok"})
	})

	// Initialize auth components with shared dependencies
	authService := auth.NewAuthService(db.Queries, redisCache, jwtService, passwordService)
	authHandler := auth.NewAuthHandler(authService, validator)
	auth.RegisterRoutes(router, authHandler)

	// Create HTTP server
	srv := &http.Server{
		Addr:    fmt.Sprintf(":%d", cfg.Server.Port),
		Handler: router,
	}

	// Start server in a goroutine
	go func() {
		log.Printf("Server starting on port %d", cfg.Server.Port)
		if err := srv.ListenAndServe(); err != nil && err != http.ErrServerClosed {
			log.Fatalf("Failed to start server: %v", err)
		}
	}()

	// Wait for interrupt signal for graceful shutdown
	quit := make(chan os.Signal, 1)
	signal.Notify(quit, syscall.SIGINT, syscall.SIGTERM)
	<-quit
	log.Println("Shutting down server...")

	// Give 30 seconds for graceful shutdown
	ctxWithTimeout, cancel := context.WithTimeout(ctx, 30*time.Second)
	defer cancel()

	// Shutdown server
	if err := srv.Shutdown(ctxWithTimeout); err != nil {
		log.Printf("Server forced to shutdown: %v", err)
	}

	log.Println("Server exited")
}
