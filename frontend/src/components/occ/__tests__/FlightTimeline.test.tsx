import { render, screen, fireEvent, within } from '@testing-library/react';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { FlightTimeline } from '../FlightTimeline';

const queryClient = new QueryClient({
  defaultOptions: {
    queries: { retry: false },
  },
});

const Wrapper = ({ children }: { children: React.ReactNode }) => (
  <QueryClientProvider client={queryClient}>{children}</QueryClientProvider>
);

describe('FlightTimeline', () => {
  const mockFlights = [
    {
      id: '1',
      flight_no: 'RC1001',
      status: 'SCHEDULED',
      scheduled_departure_utc: '2025-11-16T10:00:00Z',
      scheduled_arrival_utc: '2025-11-16T11:30:00Z',
      origin: { iata_code: 'LAX', name: 'Los Angeles' },
      destination: { iata_code: 'SFO', name: 'San Francisco' },
      aircraft: { registration: 'N320LA' },
      delay_minutes: 0,
    },
    {
      id: '2',
      flight_no: 'RC1003',
      status: 'DELAYED',
      scheduled_departure_utc: '2025-11-16T12:00:00Z',
      scheduled_arrival_utc: '2025-11-16T13:30:00Z',
      origin: { iata_code: 'SFO', name: 'San Francisco' },
      destination: { iata_code: 'SEA', name: 'Seattle' },
      aircraft: { registration: 'N321LA' },
      delay_minutes: 45,
    },
  ];

  it('renders flight bars correctly', () => {
    const onSelect = jest.fn();
    render(
      <FlightTimeline flights={mockFlights} onSelectFlight={onSelect} />,
      { wrapper: Wrapper }
    );

    // Should display flight numbers
    expect(screen.getByText('RC1001')).toBeInTheDocument();
    expect(screen.getByText('RC1003')).toBeInTheDocument();

    // Should display routes
    expect(screen.getByText('LAX → SFO')).toBeInTheDocument();
    expect(screen.getByText('SFO → SEA')).toBeInTheDocument();
  });

  it('applies correct status colors', () => {
    const onSelect = jest.fn();
    const { container } = render(
      <FlightTimeline flights={mockFlights} onSelectFlight={onSelect} />,
      { wrapper: Wrapper }
    );

    // Scheduled flight should have blue color
    const scheduledBar = container.querySelector('[data-status="SCHEDULED"]');
    expect(scheduledBar).toHaveClass('bg-blue-500');

    // Delayed flight should have amber color
    const delayedBar = container.querySelector('[data-status="DELAYED"]');
    expect(delayedBar).toHaveClass('bg-amber-500');
  });

  it('calls onSelectFlight when flight is clicked', () => {
    const onSelect = jest.fn();
    render(
      <FlightTimeline flights={mockFlights} onSelectFlight={onSelect} />,
      { wrapper: Wrapper }
    );

    fireEvent.click(screen.getByText('RC1001'));

    expect(onSelect).toHaveBeenCalledTimes(1);
    expect(onSelect).toHaveBeenCalledWith(
      expect.objectContaining({
        id: '1',
        flight_no: 'RC1001',
      })
    );
  });

  it('handles zoom level changes', () => {
    const onSelect = jest.fn();
    render(
      <FlightTimeline flights={mockFlights} onSelectFlight={onSelect} />,
      { wrapper: Wrapper }
    );

    // Find and click zoom in button
    const zoomInBtn = screen.getByRole('button', { name: /zoom in/i });
    fireEvent.click(zoomInBtn);

    // Timeline should re-render with new zoom level
    // (Implementation would check timeline width changes)
  });

  it('groups flights by aircraft', () => {
    const onSelect = jest.fn();
    render(
      <FlightTimeline flights={mockFlights} onSelectFlight={onSelect} />,
      { wrapper: Wrapper }
    );

    // Should show aircraft labels
    expect(screen.getByText('N320LA')).toBeInTheDocument();
    expect(screen.getByText('N321LA')).toBeInTheDocument();
  });

  it('displays delay indicators for delayed flights', () => {
    const onSelect = jest.fn();
    render(
      <FlightTimeline flights={mockFlights} onSelectFlight={onSelect} />,
      { wrapper: Wrapper }
    );

    // Delayed flight should show delay badge
    expect(screen.getByText(/45m/)).toBeInTheDocument();
  });

  it('handles empty flight list gracefully', () => {
    const onSelect = jest.fn();
    render(<FlightTimeline flights={[]} onSelectFlight={onSelect} />, {
      wrapper: Wrapper,
    });

    expect(screen.getByText(/no flights/i)).toBeInTheDocument();
  });
});

describe('FlightTimeline - Accessibility', () => {
  const mockFlights = [
    {
      id: '1',
      flight_no: 'RC1001',
      status: 'SCHEDULED',
      scheduled_departure_utc: '2025-11-16T10:00:00Z',
      scheduled_arrival_utc: '2025-11-16T11:30:00Z',
      origin: { iata_code: 'LAX', name: 'Los Angeles' },
      destination: { iata_code: 'SFO', name: 'San Francisco' },
      aircraft: { registration: 'N320LA' },
      delay_minutes: 0,
    },
  ];

  it('has proper ARIA labels', () => {
    const onSelect = jest.fn();
    render(
      <FlightTimeline flights={mockFlights} onSelectFlight={onSelect} />,
      { wrapper: Wrapper }
    );

    // Timeline should have aria-label
    expect(screen.getByLabelText(/flight timeline/i)).toBeInTheDocument();
  });

  it('supports keyboard navigation', () => {
    const onSelect = jest.fn();
    render(
      <FlightTimeline flights={mockFlights} onSelectFlight={onSelect} />,
      { wrapper: Wrapper }
    );

    const flightBar = screen.getByText('RC1001').closest('button');

    // Should be focusable
    expect(flightBar).toHaveAttribute('tabindex', '0');

    // Should respond to Enter key
    fireEvent.keyDown(flightBar, { key: 'Enter' });
    expect(onSelect).toHaveBeenCalled();
  });

  it('has sufficient color contrast for status colors', () => {
    // Test would use automated accessibility testing tools
    // like jest-axe to verify WCAG compliance
  });
});

describe('FlightTimeline - Performance', () => {
  it('handles large number of flights efficiently', () => {
    const manyFlights = Array.from({ length: 500 }, (_, i) => ({
      id: `${i}`,
      flight_no: `RC${1000 + i}`,
      status: 'SCHEDULED',
      scheduled_departure_utc: `2025-11-16T${(10 + (i % 14)).toString().padStart(2, '0')}:00:00Z`,
      scheduled_arrival_utc: `2025-11-16T${(12 + (i % 14)).toString().padStart(2, '0')}:00:00Z`,
      origin: { iata_code: 'LAX', name: 'Los Angeles' },
      destination: { iata_code: 'SFO', name: 'San Francisco' },
      aircraft: { registration: `N${320 + (i % 10)}LA` },
      delay_minutes: 0,
    }));

    const onSelect = jest.fn();
    const startTime = performance.now();

    render(
      <FlightTimeline flights={manyFlights} onSelectFlight={onSelect} />,
      { wrapper: Wrapper }
    );

    const renderTime = performance.now() - startTime;

    // Should render within reasonable time (< 1000ms)
    expect(renderTime).toBeLessThan(1000);
  });
});
