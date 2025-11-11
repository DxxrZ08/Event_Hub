<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>

<div class="featured-events">
    <div class="container">
        <h2>Featured Events</h2>
        <div class="carousel">
            <button class="carousel-control prev" aria-label="Previous events">
                <span aria-hidden="true">&lt;</span>
            </button>
            <div class="carousel-inner">
                <c:forEach var="event" items="${featuredEvents}">
                    <div class="carousel-item">
                        <span class="category-badge">${event.category}</span>
                        <h3>${event.name}</h3>
                        <div class="meta">
                            <span><i class="far fa-calendar"></i> 
                                <fmt:formatDate value="${event.date}" pattern="MMM dd, yyyy"/>
                            </span>
                            <span><i class="far fa-map-marker"></i> ${event.venue}</span>
                        </div>
                        <div class="capacity-info">
                            <div class="capacity-bar ${event.full ? 'full' : ''}">
                                <div class="fill" style="width: ${event.capacityPercentage}%"></div>
                            </div>
                            <div class="seats-left">
                                ${event.remainingSeats} seats remaining
                            </div>
                        </div>
                        <div class="button-group">
                            <a href="${pageContext.request.contextPath}/participant/register?eventId=${event.id}" 
                               class="button primary ${event.full ? 'disabled' : ''}"
                               ${event.full ? 'disabled' : ''}>
                                ${event.full ? 'Event Full' : 'Register Now'}
                            </a>
                            <a href="${pageContext.request.contextPath}/event/details/${event.id}" 
                               class="button outline">
                                Learn More
                            </a>
                        </div>
                        <c:if test="${event.registeredParticipants < event.earlyBirdLimit}">
                            <div class="early-bird">
                                Early Bird Available!
                            </div>
                        </c:if>
                    </div>
                </c:forEach>
            </div>
            <button class="carousel-control next" aria-label="Next events">
                <span aria-hidden="true">&gt;</span>
            </button>
        </div>
    </div>
</div>

 <script src="${pageContext.request.contextPath}/resources/js/theme.js"></script>
    <script>
document.addEventListener('DOMContentLoaded', function() {
    const carousel = document.querySelector('.carousel');
    if (!carousel) return;
    const inner = carousel.querySelector('.carousel-inner');
    const prev = carousel.querySelector('.prev');
    const next = carousel.querySelector('.next');
    const items = carousel.querySelectorAll('.carousel-item');
    let currentIndex = 0;

    function updateCarousel() {
        if (!items.length) return;
        const itemWidth = items[0].offsetWidth;
        inner.style.transform = `translateX(-${currentIndex * itemWidth}px)`;
    }

    prev.addEventListener('click', () => {
        if (currentIndex > 0) {
            currentIndex--;
            updateCarousel();
        }
    });

    next.addEventListener('click', () => {
        if (currentIndex < items.length - 1) {
            currentIndex++;
            updateCarousel();
        }
    });

    // Update on window resize
    window.addEventListener('resize', updateCarousel);

    // Initial position
    updateCarousel();
});
    </script>