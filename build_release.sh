#!/bin/bash

# V Survey - Release Build Script
# This script helps build release versions for different platforms

echo "🚀 V Survey - Release Build Script"
echo "=================================="
echo ""

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Function to print colored output
print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    print_error "Flutter is not installed or not in PATH"
    exit 1
fi

print_success "Flutter found: $(flutter --version | head -n 1)"
echo ""

# Clean previous builds
print_info "Cleaning previous builds..."
flutter clean
print_success "Clean completed"
echo ""

# Get dependencies
print_info "Getting dependencies..."
flutter pub get
print_success "Dependencies fetched"
echo ""

# Run tests
print_info "Running tests..."
if flutter test; then
    print_success "All tests passed"
else
    print_error "Tests failed. Please fix before building release."
    exit 1
fi
echo ""

# Ask user which platform to build
echo "Select platform to build:"
echo "1) Android APK"
echo "2) Android App Bundle (AAB)"
echo "3) iOS"
echo "4) Web"
echo "5) All platforms"
read -p "Enter choice [1-5]: " choice

case $choice in
    1)
        print_info "Building Android APK..."
        flutter build apk --release
        print_success "Android APK built successfully!"
        print_info "Location: build/app/outputs/flutter-apk/app-release.apk"
        ;;
    2)
        print_info "Building Android App Bundle..."
        flutter build appbundle --release
        print_success "Android App Bundle built successfully!"
        print_info "Location: build/app/outputs/bundle/release/app-release.aab"
        ;;
    3)
        print_info "Building iOS..."
        flutter build ios --release
        print_success "iOS build completed!"
        print_info "Open Xcode to archive and upload to App Store"
        ;;
    4)
        print_info "Building Web..."
        flutter build web --release
        print_success "Web build completed!"
        print_info "Location: build/web/"
        ;;
    5)
        print_info "Building all platforms..."
        
        print_info "Building Android APK..."
        flutter build apk --release
        print_success "Android APK done"
        
        print_info "Building Android App Bundle..."
        flutter build appbundle --release
        print_success "Android App Bundle done"
        
        print_info "Building Web..."
        flutter build web --release
        print_success "Web done"
        
        print_info "Building iOS..."
        flutter build ios --release
        print_success "iOS done"
        
        print_success "All platforms built successfully!"
        ;;
    *)
        print_error "Invalid choice"
        exit 1
        ;;
esac

echo ""
print_success "Build process completed!"
echo ""
print_info "Next steps:"
echo "  - Test the release build on actual devices"
echo "  - Review the distribution checklist (DISTRIBUTION_CHECKLIST.md)"
echo "  - Upload to respective app stores"
echo ""
